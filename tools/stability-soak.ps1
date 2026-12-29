# A real capture of a synthetic, moving D3D11 window on an isolated engine. Keeps the logs, samples
# and saved clips under work/stability-soak. The present loop must be visible during the test.
param(
  [ValidateRange(60, 86400)][int]$Seconds = 300,
  [ValidateSet('window', 'game')][string]$Mode = 'game',
  [ValidateSet(30, 60)][int]$Fps = 30,
  [ValidateRange(640, 3840)][int]$Width = 1280,
  [ValidateRange(360, 2160)][int]$Height = 720,
  [switch]$Freeze,
  [switch]$Timeline,
  [switch]$MediaLoad
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$bin = Join-Path $root 'runtime\bin\64bit'
$exe = Join-Path $bin 'buffrx-engine.exe'
$present = Join-Path $root 'build\buffrx-present-loop.exe'
$tools = Get-Content -LiteralPath (Join-Path $root 'work\toolchain.json') -Raw | ConvertFrom-Json
if (-not (Test-Path -LiteralPath $exe) -or -not (Test-Path -LiteralPath $present) -or
    -not $tools.ffprobe -or -not (Test-Path -LiteralPath $tools.ffprobe)) {
  throw 'Build the engine and buffrx-present-loop, and stage the probe tools first.'
}
if ($Timeline -and $Mode -ne 'window') { throw 'Use -Mode window -Timeline to keep the test on the synthetic window.' }
if ($MediaLoad -and -not $Timeline) { throw 'Use -Timeline with -MediaLoad.' }
$id = [Guid]::NewGuid().ToString('N')
$data = Join-Path $root "work\stability-soak\$id"
$clips = Join-Path $data 'clips'
New-Item -ItemType Directory -Force $clips | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)
$config = @{
  config_version = 13; start_buffering = $false; auto_game_capture = $false
  capture_mode = 'display'; capture_fps = $Fps; output_width = $Width; output_height = $Height
  codec = 'h264'; encoder = 'auto'; buffer_seconds = 10; timeline_minutes = 0
  audio_capture_mode = 'desktop'; desktop_enabled = $false; mic_enabled = $false
  clips_dir = $clips; screenshots_dir = Join-Path $data 'screenshots'; recordings_dir = Join-Path $data 'recordings'
  launch_on_startup = $false; notifications = $false; crash_recovery = $true
}
foreach ($action in @('save', 'quick', 'screenshot', 'record', 'toggle_ui', 'view_clip', 'marker')) {
  $config["hotkey_$action"] = ''; $config["hotkey_${action}_pad"] = ''
}
if ($Timeline) { $config.timeline_minutes = 30; $config.timeline_everywhere = $false }
[IO.File]::WriteAllText((Join-Path $data 'config.json'), ($config | ConvertTo-Json), $utf8)
$savedEnv = @{}
foreach ($name in @('PATH', 'BUFFRX_DATA_ROOT', 'BUFFRX_PIPE', 'BUFFRX_TEST_NO_DIALOGS', 'BUFFRX_TEST_FREEZE_VIDEO', 'BUFFRX_TEST_TIMELINE_GAME')) {
  $savedEnv[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}
# The synthetic window runs from build, outside the runtime DLL directory.
$env:PATH = $bin + ';' + $env:PATH
$env:BUFFRX_DATA_ROOT = $data
$env:BUFFRX_PIPE = "buffrx-soak-$id"
$env:BUFFRX_TEST_NO_DIALOGS = '1'
if ($Freeze) { $env:BUFFRX_TEST_FREEZE_VIDEO = '25000,6000' }
else { Remove-Item Env:BUFFRX_TEST_FREEZE_VIDEO -ErrorAction SilentlyContinue }
if ($Timeline) { $env:BUFFRX_TEST_TIMELINE_GAME = '1' }
else { Remove-Item Env:BUFFRX_TEST_TIMELINE_GAME -ErrorAction SilentlyContinue }
$argsFile = Join-Path $data 'request.json'

function Ask([string]$Command, [hashtable]$Arguments = @{}, [int]$TimeoutMs = 10000) {
  [IO.File]::WriteAllText($argsFile, ($Arguments | ConvertTo-Json -Compress), $utf8)
  $raw = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'engine-ask.ps1') $Command -ArgumentsFile $argsFile -TimeoutMs $TimeoutMs
  if ($LASTEXITCODE -ne 0) { throw "No reply to $Command" }
  $reply = $raw | ConvertFrom-Json
  if (-not $reply.ok) { throw "$Command failed: $($reply.error)" }
  return $reply.data
}

function Start-MediaAsk([string]$Command, [hashtable]$Arguments) {
  $requestPath = Join-Path $data "$Command.request.json"
  $replyPath = Join-Path $data "$Command.reply.json"
  $errorPath = Join-Path $data "$Command.error.log"
  [IO.File]::WriteAllText($requestPath, ($Arguments | ConvertTo-Json -Compress), $utf8)
  $askPath = Join-Path $PSScriptRoot 'engine-ask.ps1'
  $commandLine = '-NoProfile -ExecutionPolicy Bypass -File "{0}" {1} -ArgumentsFile "{2}" -TimeoutMs 120000' -f $askPath, $Command, $requestPath
  $process = Start-Process -FilePath powershell.exe -ArgumentList $commandLine -PassThru -WindowStyle Hidden `
    -RedirectStandardOutput $replyPath -RedirectStandardError $errorPath
  $null = $process.Handle  # keep an exit-status handle even if the request finishes before Receive-MediaAsk
  return [pscustomobject]@{ Command = $Command; Process = $process; Reply = $replyPath }
}

function Receive-MediaAsk($Job) {
  if (-not $Job.Process.WaitForExit(120000)) { throw "$($Job.Command) timed out." }
  $exitCode = $Job.Process.ExitCode
  if ($null -ne $exitCode -and $exitCode -ne 0) { throw "$($Job.Command) exited with code $exitCode." }
  $reply = Get-Content -LiteralPath $Job.Reply -Raw | ConvertFrom-Json
  if (-not $reply.ok) { throw "$($Job.Command) failed: $($reply.error)" }
  return $reply.data
}

if (-not ('SoakExit' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class SoakExit {
    public delegate bool EnumProc(IntPtr hwnd, IntPtr data);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc fn, IntPtr data);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint owner);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr hwnd, StringBuilder name, int count);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr hwnd, uint msg, IntPtr wp, IntPtr lp);
    public static bool EndEngine(uint pid) {
        bool sent = false;
        EnumWindows((hwnd, unused) => {
            uint owner;
            GetWindowThreadProcessId(hwnd, out owner);
            if (owner != pid) return true;
            var name = new StringBuilder(128);
            GetClassName(hwnd, name, name.Capacity);
            if (name.ToString() != "BuffrX.Engine.MessageWindow") return true;
            sent = PostMessage(hwnd, 0x16, new IntPtr(1), IntPtr.Zero); // WM_ENDSESSION to this test engine only
            return false;
        }, IntPtr.Zero);
        return sent;
    }
}
'@
}

$engine = $null
$loop = $null
$mediaJobs = @()
$samples = New-Object 'System.Collections.Generic.List[object]'
try {
  $loop = Start-Process -FilePath $present -ArgumentList '--seconds', ($Seconds + 240), '--width', $Width, '--height', $Height, '--motion', '1', '--cap', '60' `
    -PassThru -WindowStyle Normal -RedirectStandardOutput (Join-Path $data 'present.out.log') -RedirectStandardError (Join-Path $data 'present.err.log')
  $engine = Start-Process -FilePath $exe -WorkingDirectory $bin -ArgumentList '--minimized' -PassThru -WindowStyle Hidden `
    -RedirectStandardOutput (Join-Path $data 'engine.out.log') -RedirectStandardError (Join-Path $data 'engine.err.log')
  $deadline = (Get-Date).AddSeconds(60)
  $target = $null
  do {
    if ($engine.HasExited -or $loop.HasExited) { throw 'A test process exited during startup.' }
    try { $target = Ask 'sources.windows' | Where-Object { $_.exe -like '*buffrx-present-loop*' } | Select-Object -First 1 } catch {}
    if (-not $target) { Start-Sleep -Milliseconds 500 }
  } until ($target -or (Get-Date) -ge $deadline)
  if (-not $target) { throw 'The synthetic window was not found.' }
  if ($Mode -eq 'game') { Ask 'capture.set' @{ mode = 'game'; game_title = $target.id } | Out-Null }
  else { Ask 'capture.set' @{ mode = 'window'; window_id = $target.id } | Out-Null }
  Ask 'buffer.start' | Out-Null
  $clock = [Diagnostics.Stopwatch]::StartNew()
  $lastHealthy = 0.0
  $lastTimelineWriting = 0.0
  $nextSave = 15.0
  $saves = 0
  do {
    if ($engine.HasExited -or $loop.HasExited) { throw 'A test process exited during capture.' }
    $status = $null
    try { $status = Ask 'status.get' } catch { Write-Warning $_.Exception.Message }
    $elapsed = $clock.Elapsed.TotalSeconds
    $engine.Refresh()
    $healthy = $status -and $status.buffer_state -eq 'on' -and $status.capture_ready -and $status.stats.capture_fps -gt 0
    if ($healthy) { $lastHealthy = $elapsed }
    if ($status -and $status.timeline.state -eq 'writing') { $lastTimelineWriting = $elapsed }
    $row = [pscustomobject]@{
      Seconds = [math]::Round($elapsed, 1); State = if ($status) { $status.buffer_state } else { 'no-reply' }
      CaptureFps = $status.stats.capture_fps; EncoderFps = $status.stats.encoder_fps
      RingSeconds = $status.stats.ring.held_seconds; RingBytes = $status.stats.ring.used_bytes
      Restarts = $status.stats.restarts; Saved = $status.stats.saved_clips
      Timeline = $status.timeline.state
      PrivateMiB = [math]::Round($engine.PrivateMemorySize64 / 1MB, 1); WorkingSetMiB = [math]::Round($engine.WorkingSet64 / 1MB, 1)
      Handles = $engine.HandleCount; Threads = $engine.Threads.Count
      CpuSeconds = [math]::Round($engine.TotalProcessorTime.TotalSeconds, 2)
    }
    $samples.Add($row)
    $row | Export-Csv -LiteralPath (Join-Path $data 'samples.csv') -Append
    Write-Host ("{0:N0}s {1} fps={2} ring={3:N1}s private={4}MiB" -f $elapsed, $row.State, $row.CaptureFps, $row.RingSeconds, $row.PrivateMiB)
    if ($elapsed - $lastHealthy -gt 30) { throw 'Capture was unavailable for more than 30 seconds.' }
    if ($Timeline -and $elapsed - $lastTimelineWriting -gt 30) { throw 'Timeline stopped writing for more than 30 seconds.' }
    if ($healthy -and $elapsed -ge $nextSave -and $status.stats.ring.held_seconds -ge 5) {
      Ask 'buffer.save' @{ seconds = 5 } | Out-Null
      $saves++
      $nextSave = $elapsed + 30
    }
    if ($elapsed -lt $Seconds) { Start-Sleep -Seconds 3 }
  } while ($elapsed -lt $Seconds)
  if ($saves -eq 0 -or -not $healthy -or ($Timeline -and $status.timeline.state -ne 'writing')) {
    throw 'No replay was requested or capture did not finish healthy.'
  }
  if ($Timeline) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $timelineReply = Ask 'timeline.get'
    $end = [int64]$timelineReply.available_end_ms
    Write-Host "Timeline query: $($timer.ElapsedMilliseconds)ms, available end: ${end}ms"
    if ($end -lt 15000) { throw 'Timeline has no published range to save.' }
    if ($MediaLoad) {
      $session = $timelineReply.session
      $times = @(0..23 | ForEach-Object { [int64]($end - 30000 + $_ * 1200) } | Where-Object { $_ -ge 0 })
      $mediaJobs += Start-MediaAsk 'timeline.thumbs' @{ session = $session; times_ms = $times }
      $mediaJobs += Start-MediaAsk 'timeline.loudness' @{ session = $session; from_ms = [math]::Max(0, $end - 30000); to_ms = $end }
      # The workers log the commands when they begin, so the queries run during media activity.
      $mediaDeadline = (Get-Date).AddSeconds(5)
      do {
        $started = Select-String -LiteralPath (Join-Path $data 'engine.err.log') -SimpleMatch 'command: timeline.thumbs' -Quiet
        if (-not $started) { Start-Sleep -Milliseconds 100 }
      } until ($started -or (Get-Date) -ge $mediaDeadline)
      if (-not $started) { throw 'Thumbnail generation did not start.' }
      $timer.Restart()
      Ask 'timeline.get' @{ session = $session; list = $false } | Out-Null
      Ask 'status.get' | Out-Null
      Write-Host "Timeline and status queries during media work: $($timer.ElapsedMilliseconds)ms."
    }
    $timer.Restart()
    $savedRange = Ask 'timeline.save' @{ start_ms = ($end - 10000); end_ms = $end } 180000
    if (-not $savedRange.file) { throw 'The Timeline range was not saved.' }
    if ([IO.Path]::GetFileName($savedRange.file) -notlike "$([IO.Path]::GetFileNameWithoutExtension($target.exe)) Timeline *") {
      throw "The default Timeline name does not start with the captured program name: $($savedRange.file)"
    }
    Write-Host "Timeline range saved in $($timer.ElapsedMilliseconds)ms."
    $saves++
    if ($MediaLoad) {
      $thumbs = Receive-MediaAsk $mediaJobs[0]
      Receive-MediaAsk $mediaJobs[1] | Out-Null
      if (-not $thumbs.thumbs) { throw 'No Timeline thumbnail was generated.' }
      Write-Host "Media load completed: $(@($thumbs.thumbs).Count) thumbnails."
    }
  }
  $deadline = (Get-Date).AddSeconds(30)
  do {
    $files = @(Get-ChildItem -LiteralPath $clips -Recurse -File -Filter '*.mp4')
    if ($files.Count -lt $saves) { Start-Sleep -Seconds 1 }
  } until ($files.Count -ge $saves -or (Get-Date) -ge $deadline)
  if ($files.Count -lt $saves) { throw "Expected at least $saves clips, found $($files.Count)." }
  foreach ($file in $files) {
    $probe = & $tools.ffprobe -v error -select_streams v:0 -count_frames -show_entries 'format=duration:stream=nb_read_frames' -of json $file.FullName
    if ($LASTEXITCODE -ne 0 -or -not $probe) { throw "Unreadable replay: $($file.Name)" }
    $media = $probe | ConvertFrom-Json
    if ([double]::Parse($media.format.duration, [Globalization.CultureInfo]::InvariantCulture) -lt 4 -or
        [int]$media.streams[0].nb_read_frames -lt 60) { throw "Replay too short or missing frames: $($file.Name)" }
  }
  if ($Freeze -and -not (Select-String -LiteralPath (Join-Path $data 'engine.err.log') -SimpleMatch 'test freeze: the graphics thread is suspended' -Quiet)) {
    throw 'The requested graphics freeze was not observed.'
  }
  Ask 'buffer.stop' | Out-Null
  if ($Timeline) {
    $chunks = @(Get-ChildItem -LiteralPath (Join-Path $data 'recordings') -Recurse -File -Filter '*.mp4' -ErrorAction SilentlyContinue)
    if ($chunks.Count -eq 0) { throw 'Timeline wrote no chunks.' }
    Write-Host "Timeline wrote $($chunks.Count) chunks."
  }
  Write-Host "PASS: $($files.Count) readable clips, $($samples.Count) samples. Data: $data"
} finally {
  foreach ($job in $mediaJobs) {
    if (-not $job.Process.HasExited) { Stop-Process -Id $job.Process.Id -Force }
  }
  if ($engine -and -not $engine.HasExited) {
    if ([SoakExit]::EndEngine($engine.Id)) { [void]$engine.WaitForExit(30000) }
    if (-not $engine.HasExited) { Stop-Process -Id $engine.Id -Force }
  }
  if ($loop -and -not $loop.HasExited) {
    if ($loop.CloseMainWindow()) { [void]$loop.WaitForExit(3000) }
    if (-not $loop.HasExited) { Stop-Process -Id $loop.Id -Force }
  }
  foreach ($name in $savedEnv.Keys) { [Environment]::SetEnvironmentVariable($name, $savedEnv[$name], 'Process') }
  Write-Host "Evidence: $data"
}
