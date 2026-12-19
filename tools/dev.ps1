<#
.SYNOPSIS
Local development commands for the Windows checkout.
.EXAMPLE
  .\tools\dev.ps1 engine
  .\tools\dev.ps1 run
#>
param(
  [ValidateSet('help', 'setup', 'build', 'engine', 'editor', 'share', 'init', 'run', 'smoke', 'status', 'logs', 'console', 'web', 'bridge', 'check', 'native', 'rust', 'i18n')]
  [string]$Action = 'help'
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$data = Join-Path $root 'data\development'
$bin = Join-Path $root 'runtime\bin\64bit'
$engine = Join-Path $bin 'buffrx-engine.exe'
$environmentNames = @('BUFFRX_DATA_ROOT', 'BUFFRX_PIPE', 'CMAKE_BUILD_PARALLEL_LEVEL', 'CARGO_BUILD_JOBS',
  'CMAKE_EXPORT_COMPILE_COMMANDS', 'CARGO_HOME', 'RUSTUP_HOME', 'RUSTUP_TOOLCHAIN', 'PATH',
  'RC', 'BUFFRX_LLVM_RC', 'CARGO_ENCODED_RUSTFLAGS', 'BUFFRX_FFPROBE')
$previousEnvironment = @{}
foreach ($name in $environmentNames) { $previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name) }
$env:BUFFRX_DATA_ROOT = $data
$env:BUFFRX_PIPE = 'buffrx-cn-development'
if (-not $env:CMAKE_BUILD_PARALLEL_LEVEL) { $env:CMAKE_BUILD_PARALLEL_LEVEL = '4' }
if (-not $env:CARGO_BUILD_JOBS) { $env:CARGO_BUILD_JOBS = '3' }
$env:CMAKE_EXPORT_COMPILE_COMMANDS = 'ON'
$toolchainManifest = Join-Path $root 'work\toolchain.json'
if (Test-Path -LiteralPath $toolchainManifest) {
  $ffprobe = (Get-Content -LiteralPath $toolchainManifest -Raw | ConvertFrom-Json).ffprobe
  if ($ffprobe -and (Test-Path -LiteralPath $ffprobe)) {
    $env:BUFFRX_FFPROBE = $ffprobe
    $env:PATH = (Split-Path -Parent $ffprobe) + ';' + $env:PATH
  }
}

function Invoke-Native([scriptblock]$Command) {
  $global:LASTEXITCODE = 0
  & $Command
  if ($LASTEXITCODE -ne 0) { throw "Command failed (exit $LASTEXITCODE)." }
}

function Assert-DevelopmentStopped {
  $running = Get-Process -Name 'buffrx-engine', 'buffrx-ui', 'buffrx-share' -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -and $_.Path.StartsWith($bin + '\', [StringComparison]::OrdinalIgnoreCase) }
  if ($running) { throw 'Exit the development app from its tray menu and close its editor before rebuilding.' }
}

function Build-EditorPage {
  # Do not refresh the embedded page's timestamps on every native build. That would also force a
  # costly Tauri relink. Include names and contents so added and deleted inputs invalidate the cache.
  $inputs = @(
    Get-ChildItem -LiteralPath (Join-Path $root 'ui\src') -Recurse -File
    foreach ($name in @('index.html', 'timeline.html', 'package.json', 'package-lock.json', 'vite.config.ts', 'tsconfig.json')) {
      Get-Item -LiteralPath (Join-Path $root "ui\$name")
    }
  ) | Sort-Object FullName
  $signature = @($inputs | ForEach-Object {
    $_.FullName.Substring($root.Length) + ' ' + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
  }) -join "`n"
  $manifest = Join-Path $root 'work\dev-ui-inputs.txt'
  if ((Test-Path -LiteralPath $manifest) -and (Test-Path 'ui/dist/index.html') -and
      (Test-Path 'ui/dist/timeline.html') -and ([IO.File]::ReadAllText($manifest) -eq $signature)) {
    Write-Host 'Editor page is current.'
    return
  }
  Invoke-Native { npm.cmd --prefix ui run build }
  [IO.File]::WriteAllText($manifest, $signature, (New-Object Text.UTF8Encoding($false)))
}

function Initialize-DevelopmentData {
  New-Item -ItemType Directory -Force $data | Out-Null
  $config = Join-Path $data 'config.json'
  if (Test-Path -LiteralPath $config) { return }
  $settings = @{
    config_version = 13
    language = 'zh-CN'
    clips_dir = Join-Path $data 'clips'
    screenshots_dir = Join-Path $data 'screenshots'
    recordings_dir = Join-Path $data 'recordings'
    start_buffering = $false
    auto_game_capture = $false
    launch_on_startup = $false
    audio_capture_mode = 'auto'
  }
  foreach ($hotkey in @('save', 'quick', 'screenshot', 'record', 'toggle_ui', 'view_clip', 'marker')) {
    $settings["hotkey_$hotkey"] = ''
    $settings["hotkey_${hotkey}_pad"] = ''
  }
  foreach ($folder in @('clips', 'screenshots', 'recordings')) {
    New-Item -ItemType Directory -Force (Join-Path $data $folder) | Out-Null
  }
  [IO.File]::WriteAllText($config, ($settings | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
}

Push-Location $root
try {
  switch ($Action) {
    'help' {
      Write-Host 'setup   Restore pinned dependencies'
      Write-Host 'build   Full app (incremental)    engine  Native only'
      Write-Host 'editor  React + Tauri             share   Sharing helper'
      Write-Host 'run     Start dev app             status  Engine status'
      Write-Host 'logs    Follow engine log         web     Vite mock UI'
      Write-Host 'console Follow verbose console log'
      Write-Host 'bridge  Browser with dev engine   check   Editor + native checks'
      Write-Host 'native  Native checks             rust    Rust tests'
      Write-Host 'i18n    Translation coverage      smoke   Engine startup check'
      Write-Host "Development data: $data"
    }
    'setup' {
      Assert-DevelopmentStopped
      & (Join-Path $PSScriptRoot 'bootstrap-toolchain.ps1') -ProbeTools
      & (Join-Path $PSScriptRoot 'bootstrap-rust.ps1')
      $env:CARGO_HOME = Join-Path $root 'work\cargo'
      $env:RUSTUP_HOME = Join-Path $root 'work\rustup'
      $rust = Get-Content -LiteralPath (Join-Path $root 'work\rust-toolchain.json') -Raw | ConvertFrom-Json
      Invoke-Native { & (Join-Path $env:CARGO_HOME 'bin\rustup.exe') component add rust-src --toolchain $rust.toolchain }
      & (Join-Path $PSScriptRoot 'prepare-runtime.ps1')
      & (Join-Path $PSScriptRoot 'prepare-headers.ps1')
      Invoke-Native { npm.cmd ci --prefix ui }
    }
    'build' {
      Assert-DevelopmentStopped
      Build-EditorPage
      & (Join-Path $PSScriptRoot 'build.ps1') -AutoUpdate:$false -ProductOnly
    }
    'engine' {
      Assert-DevelopmentStopped
      & (Join-Path $PSScriptRoot 'build.ps1') -Target buffrx-engine -AutoUpdate:$false
    }
    'editor' {
      Assert-DevelopmentStopped
      Build-EditorPage
      & (Join-Path $PSScriptRoot 'build.ps1') -Target buffrx-ui -AutoUpdate:$false
    }
    'share' {
      Assert-DevelopmentStopped
      & (Join-Path $PSScriptRoot 'build.ps1') -Target buffrx-share -AutoUpdate:$false
    }
    'run' {
      Assert-DevelopmentStopped
      if (-not (Test-Path -LiteralPath $engine)) { throw 'Build the development app first: tools/dev.ps1 build' }
      Initialize-DevelopmentData
      $logDirectory = Join-Path $data 'logs'
      New-Item -ItemType Directory -Force $logDirectory | Out-Null
      Start-Process -FilePath $engine -ArgumentList '--show' -WorkingDirectory $bin -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $logDirectory 'console.out.log') `
        -RedirectStandardError (Join-Path $logDirectory 'console.err.log')
    }
    'init' {
      Assert-DevelopmentStopped
      Initialize-DevelopmentData
    }
    'smoke' {
      Assert-DevelopmentStopped
      Initialize-DevelopmentData
      Invoke-Native { & $engine --package-smoke-test }
    }
    'status' { & (Join-Path $PSScriptRoot 'engine-ask.ps1') 'status.get' }
    'logs' { Get-Content -LiteralPath (Join-Path $data 'logs\engine.log') -Encoding UTF8 -Tail 100 -Wait }
    'console' { Get-Content -LiteralPath (Join-Path $data 'logs\console.err.log') -Encoding UTF8 -Tail 100 -Wait }
    'web' { Invoke-Native { npm.cmd --prefix ui run dev } }
    'bridge' {
      Build-EditorPage
      Invoke-Native { node tools/dev-bridge.mjs }
    }
    'check' {
      & (Join-Path $PSScriptRoot 'verify.ps1') -Area Editor
      & (Join-Path $PSScriptRoot 'verify.ps1') -Area Native
    }
    'native' { & (Join-Path $PSScriptRoot 'verify.ps1') -Area Native }
    'rust' { & (Join-Path $PSScriptRoot 'verify.ps1') -Area Rust }
    'i18n' { & (Join-Path $PSScriptRoot 'check-i18n.ps1') }
  }
} finally {
  Pop-Location
  foreach ($name in $environmentNames) { [Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], 'Process') }
}
