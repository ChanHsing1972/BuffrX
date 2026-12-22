// A replay muxer owns its stdin and process. A stuck child or disk write must not keep a ring alive forever.
#pragma once

#include <windows.h>
#include <bcrypt.h>

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "../shared/pipe.h"

namespace bx {

// Win32's command-line quoting rules, including empty arguments and backslashes before a final quote.
inline std::wstring mux_command_line(const std::vector<std::wstring>& arguments) {
  std::wstring command;
  for (const auto& arg : arguments) {
    if (!command.empty()) command += L' ';
    command += L'"';
    size_t slashes = 0;
    for (wchar_t c : arg) {
      if (c == L'\\') { ++slashes; continue; }
      command.append(c == L'"' ? slashes * 2 + 1 : slashes, L'\\');
      slashes = 0;
      command += c;
    }
    command.append(slashes * 2, L'\\');
    command += L'"';
  }
  return command;
}

class MuxProcess {
public:
  static std::unique_ptr<MuxProcess> start(const std::vector<std::wstring>& arguments) {
    if (arguments.empty() || arguments[0].empty()) return nullptr;
    auto result = std::unique_ptr<MuxProcess>(new MuxProcess);
    // An anonymous pipe opened by CreatePipe cannot do overlapped writes. Create its two ends
    // explicitly instead, and give only the synchronous read end to the child.
    unsigned char random[16]{};
    if (BCryptGenRandom(nullptr, random, sizeof(random), BCRYPT_USE_SYSTEM_PREFERRED_RNG) != 0) return nullptr;
    std::wstring name = L"\\\\.\\pipe\\buffrx-mux-";
    constexpr wchar_t hex[] = L"0123456789abcdef";
    for (unsigned char byte : random) {
      name += hex[byte >> 4];
      name += hex[byte & 15];
    }
    result->input_ = CreateNamedPipeW(name.c_str(), PIPE_ACCESS_OUTBOUND | FILE_FLAG_OVERLAPPED | FILE_FLAG_FIRST_PIPE_INSTANCE,
                                     PIPE_TYPE_BYTE | PIPE_READMODE_BYTE | PIPE_WAIT | kPipeRejectRemote, 1, 65536, 0, 0, nullptr);
    if (result->input_ == INVALID_HANDLE_VALUE) return nullptr;
    SECURITY_ATTRIBUTES inherit{sizeof(inherit), nullptr, TRUE};
    HANDLE read = CreateFileW(name.c_str(), GENERIC_READ, 0, &inherit, OPEN_EXISTING, 0, nullptr);
    if (read == INVALID_HANDLE_VALUE) return nullptr;
    HANDLE sink = CreateFileW(L"NUL", GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE, &inherit, OPEN_EXISTING, 0, nullptr);
    result->event_ = CreateEventW(nullptr, TRUE, FALSE, nullptr);
    bool connected = false;
    if (sink != INVALID_HANDLE_VALUE && result->event_) {
      OVERLAPPED connect{};
      connect.hEvent = result->event_;
      // CreateFile connected before this call. No asynchronous connect is needed.
      connected = ConnectNamedPipe(result->input_, &connect) || GetLastError() == ERROR_PIPE_CONNECTED;
      if (!connected && GetLastError() == ERROR_IO_PENDING) {
        CancelIoEx(result->input_, &connect);
        DWORD ignored = 0;
        GetOverlappedResult(result->input_, &connect, &ignored, TRUE);
      }
    }
    PROCESS_INFORMATION process{};
    if (connected) {
      STARTUPINFOEXW startup{};
      startup.StartupInfo.cb = sizeof(startup);
      startup.StartupInfo.dwFlags = STARTF_USESTDHANDLES;
      startup.StartupInfo.hStdInput = read;
      // OBS's pipe left a separate stderr pipe unread. A verbose muxer could fill it and deadlock.
      startup.StartupInfo.hStdOutput = sink;
      startup.StartupInfo.hStdError = sink;
      SIZE_T bytes = 0;
      InitializeProcThreadAttributeList(nullptr, 1, 0, &bytes);
      std::vector<unsigned char> attributes(bytes);
      startup.lpAttributeList = reinterpret_cast<LPPROC_THREAD_ATTRIBUTE_LIST>(attributes.data());
      if (InitializeProcThreadAttributeList(startup.lpAttributeList, 1, 0, &bytes)) {
        HANDLE handles[] = {read, sink};
        if (UpdateProcThreadAttribute(startup.lpAttributeList, 0, PROC_THREAD_ATTRIBUTE_HANDLE_LIST,
                                      handles, sizeof(handles), nullptr, nullptr)) {
          auto command = mux_command_line(arguments);
          CreateProcessW(arguments[0].c_str(), command.data(), nullptr, nullptr, TRUE,
                         CREATE_NO_WINDOW | EXTENDED_STARTUPINFO_PRESENT | BELOW_NORMAL_PRIORITY_CLASS,
                         nullptr, nullptr, &startup.StartupInfo, &process);
        }
        DeleteProcThreadAttributeList(startup.lpAttributeList);
      }
    }
    CloseHandle(read);
    if (sink != INVALID_HANDLE_VALUE) CloseHandle(sink);
    if (!process.hProcess) return nullptr;
    CloseHandle(process.hThread);
    result->process_ = process.hProcess;
    result->job_ = CreateJobObjectW(nullptr, nullptr);
    if (result->job_) {
      JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits{};
      limits.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
      if (!SetInformationJobObject(result->job_, JobObjectExtendedLimitInformation, &limits, sizeof(limits)) ||
          !AssignProcessToJobObject(result->job_, result->process_)) {
        CloseHandle(result->job_);
        result->job_ = nullptr;
      }
    }
    return result;
  }

  ~MuxProcess() { finish(); if (event_) CloseHandle(event_); }
  MuxProcess(const MuxProcess&) = delete;
  MuxProcess& operator=(const MuxProcess&) = delete;

  bool write(const void* buffer, DWORD size, DWORD timeout_ms = 15000) {
    if (failed_ || input_ == INVALID_HANDLE_VALUE) return false;
    auto* cursor = const_cast<unsigned char*>(static_cast<const unsigned char*>(buffer));
    while (size) {
      DWORD sent = 0;
      if (!pipe_overlapped_transfer(input_, cursor, size, &sent, transfer_, event_, timeout_ms, true, nullptr) || !sent) {
        failed_ = true;
        if (process_) TerminateProcess(process_, 1);
        return false;
      }
      cursor += sent;
      size -= sent;
    }
    return true;
  }

  int finish(DWORD timeout_ms = 30000) {
    if (input_ != INVALID_HANDLE_VALUE) { CloseHandle(input_); input_ = INVALID_HANDLE_VALUE; }
    if (!process_) return failed_ ? 1 : 0;
    if (WaitForSingleObject(process_, timeout_ms) != WAIT_OBJECT_0) {
      failed_ = true;
      TerminateProcess(process_, 1);
      WaitForSingleObject(process_, 5000);
    }
    DWORD code = 1;
    GetExitCodeProcess(process_, &code);
    CloseHandle(process_);
    process_ = nullptr;
    if (job_) { CloseHandle(job_); job_ = nullptr; }
    return failed_ ? 1 : static_cast<int>(code);
  }

private:
  MuxProcess() = default;
  HANDLE input_ = INVALID_HANDLE_VALUE;
  HANDLE process_ = nullptr;
  HANDLE job_ = nullptr;
  HANDLE event_ = nullptr;
  OVERLAPPED transfer_{};
  bool failed_ = false;
};

}  // namespace bx
