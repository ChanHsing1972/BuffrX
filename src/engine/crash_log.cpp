#include "crash_log.h"

#include "../shared/log.h"

#include <windows.h>

#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <exception>

namespace bx {
namespace {

// What the handler saw.
std::atomic<DWORD> g_fault_code{0};
std::atomic<void*> g_fault_address{nullptr};
std::atomic<uint64_t> g_cpp_throws{0};

// The report file, opened once. The handler writes to it directly: the C runtime may not be used
// there, and the process is often gone before the tick can report anything.
HANDLE g_report = INVALID_HANDLE_VALUE;

// The report is built by hand: no C runtime, no allocation, no lock. These three do the work.
void append(char* buffer, size_t size, size_t& used, const char* text) {
  while (*text && used + 1 < size) buffer[used++] = *text++;
  buffer[used] = '\0';
}

void append_hex(char* buffer, size_t size, size_t& used, uintptr_t value) {
  char digits[24] = {0};
  int count = 0;
  if (!value) {
    digits[count++] = '0';
  } else {
    while (value && count < 20) {
      digits[count++] = "0123456789abcdef"[value & 0xF];
      value >>= 4;
    }
  }
  char reversed[24] = {0};
  for (int i = 0; i < count; ++i) reversed[i] = digits[count - 1 - i];
  append(buffer, size, used, reversed);
}

void append_module(char* buffer, size_t size, size_t& used, void* module, uintptr_t offset) {
  if (!module) {
    append(buffer, size, used, "an unknown module+0x");
    append_hex(buffer, size, used, offset);
    return;
  }
  char name[MAX_PATH] = {0};
  GetModuleFileNameA(static_cast<HMODULE>(module), name, sizeof(name));
  const char* leaf = name;
  for (const char* c = name; *c; ++c) {
    if (*c == '\\' || *c == '/') leaf = c + 1;
  }
  append(buffer, size, used, leaf);
  append(buffer, size, used, "+0x");
  append_hex(buffer, size, used, offset);
}

// Writes the report where it cannot be lost: the log file, opened for append, written with nothing
// but the operating system. The tick repeats the same words in the ordinary log.
void write_report(DWORD code, void* address) {
  if (g_report == INVALID_HANDLE_VALUE) return;
  char buffer[512] = {0};
  size_t used = 0;
  append(buffer, sizeof(buffer), used, "[exception] raised in the engine (code 0x");
  append_hex(buffer, sizeof(buffer), used, code);
  append(buffer, sizeof(buffer), used, ") in ");
  HMODULE module = nullptr;
  if (address) {
    GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                       reinterpret_cast<LPCSTR>(address), &module);
  }
  append_module(buffer, sizeof(buffer), used, module,
                reinterpret_cast<uintptr_t>(address) - reinterpret_cast<uintptr_t>(module));
  append(buffer, sizeof(buffer), used, "\r\n");
  DWORD written = 0;
  WriteFile(g_report, buffer, static_cast<DWORD>(used), &written, nullptr);
}

// The handler. Nothing here may touch the C runtime, and it must not walk the stack either: the
// graphics backend raises exceptions of its own while it works, and unwinding inside that handler
// is what brought the engine down - the fault ended up in ntdll's heap, with the log empty.
//
// What it does is the least: two stores, a report written with nothing but the operating system,
// and a return. The report is small on purpose - the code, the address and the module it is in.
LONG WINAPI on_fault(EXCEPTION_POINTERS* info) {
  if (!info || !info->ExceptionRecord) return EXCEPTION_CONTINUE_SEARCH;
  const DWORD code = info->ExceptionRecord->ExceptionCode;
  // Windows sends every C++ DLL a thread-detach notice with this code. It is not a fault.
  if (code == 0x406D1388) return EXCEPTION_CONTINUE_SEARCH;
  // C++ first-chance throws can be handled by the runtime. Never inspect their ABI-specific memory.
  // Count them without writing to disk. Fatal throws are logged by on_terminate.
  if (code == 0xe06d7363) {
    g_cpp_throws.fetch_add(1, std::memory_order_relaxed);
    return EXCEPTION_CONTINUE_SEARCH;
  }
  g_fault_code.store(code, std::memory_order_relaxed);
  g_fault_address.store(info->ExceptionRecord->ExceptionAddress, std::memory_order_relaxed);
  write_report(code, info->ExceptionRecord->ExceptionAddress);
  // Keep looking: the exception may be one libobs handles itself, and saying so is its business.
  return EXCEPTION_CONTINUE_SEARCH;
}

// Called when an exception escapes every handler and the process is about to end. It is handed the
// exception itself, so the log says what it was. A bare rethrow with no active exception is itself an
// exception, which re-enters this handler until the stack is gone and nothing is written.
void on_terminate() {
  char line[512] = {0};
  const std::exception_ptr failure = std::current_exception();
  if (failure) {
    try {
      std::rethrow_exception(failure);
    } catch (const std::exception& error) {
      std::snprintf(line, sizeof(line), "the engine is ending: %s", error.what());
    } catch (...) {
      std::snprintf(line, sizeof(line), "the engine is ending with an unknown error");
    }
  } else {
    std::snprintf(line, sizeof(line), "the engine is ending: std::terminate was called with no active exception");
  }
  BX_LOG_ERROR("%s", line);
  Log::instance().flush_for(std::chrono::milliseconds(250));
}

}  // namespace

void install_crash_handler() {
  // An independent append handle preserves exception diagnostics while the ordinary log
  // rotates during a long run. It is never used by the normal logging worker.
  const std::string& log = Log::instance().path();
  if (!log.empty()) {
    const std::string path = log + ".crash";
    WIN32_FILE_ATTRIBUTE_DATA attrs{};
    if (GetFileAttributesExA(path.c_str(), GetFileExInfoStandard, &attrs) &&
        (attrs.nFileSizeHigh != 0 || attrs.nFileSizeLow > 4 * 1024 * 1024)) {
      MoveFileExA(path.c_str(), (path + ".1").c_str(), MOVEFILE_REPLACE_EXISTING);
    }
    g_report = CreateFileA(path.c_str(), FILE_APPEND_DATA, FILE_SHARE_READ | FILE_SHARE_WRITE, nullptr,
                           OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
  }
  AddVectoredExceptionHandler(1, on_fault);
  std::set_terminate(on_terminate);
}

void report_fault() {
  static uint64_t last_report = GetTickCount64();
  const uint64_t now = GetTickCount64();
  if (now - last_report >= 60000) {
    last_report = now;
    const uint64_t count = g_cpp_throws.exchange(0, std::memory_order_relaxed);
    if (count) BX_LOG_DEBUG("%llu first-chance C++ exceptions in the last minute", static_cast<unsigned long long>(count));
  }
  const DWORD code = g_fault_code.exchange(0, std::memory_order_relaxed);
  if (code == 0) return;
  void* address = g_fault_address.exchange(nullptr, std::memory_order_relaxed);
  char where[160] = {0};
  HMODULE module = nullptr;
  if (address) {
    GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                       reinterpret_cast<LPCSTR>(address), &module);
  }
  if (module) {
    char name[MAX_PATH] = {0};
    GetModuleFileNameA(module, name, sizeof(name));
    const char* leaf = name;
    for (const char* c = name; *c; ++c) {
      if (*c == '\\' || *c == '/') leaf = c + 1;
    }
    std::snprintf(where, sizeof(where), "%s+0x%llx", leaf,
                  static_cast<unsigned long long>(reinterpret_cast<uintptr_t>(address) -
                                                reinterpret_cast<uintptr_t>(module)));
  }
  BX_LOG_WARN("an exception was raised (code 0x%08lx) in %s", code, where);
}

}  // namespace bx
