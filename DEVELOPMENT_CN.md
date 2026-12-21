# BuffrX-CN 本地开发

在仓库根目录打开 PowerShell 或 VS Code。开发工具由项目自己的脚本管理，安装在 `work/`，生成文件集中放在 `build/`、`build-contrib/`、`runtime/` 和 `ui/dist/`。

## 日常工作流

| 操作 | 命令 |
| --- | --- |
| 安装或恢复锁定依赖 | `./tools/dev.ps1 setup` |
| 构建全部组件 | `./tools/dev.ps1 build` |
| 增量构建 C++ 引擎及原生界面 | `./tools/dev.ps1 engine` |
| 构建前端及 Tauri 宿主 | `./tools/dev.ps1 editor` |
| 构建分享辅助程序 | `./tools/dev.ps1 share` |
| 启动开发版 | `./tools/dev.ps1 run` |
| 引擎启动自检 | `./tools/dev.ps1 smoke` |
| 查询引擎状态 | `./tools/dev.ps1 status` |
| 实时查看日志 | `./tools/dev.ps1 logs` |
| 查看最近一次启动的详细控制台日志 | `./tools/dev.ps1 console` |
| 浏览器前端开发 (Vite、模拟数据) | `./tools/dev.ps1 web` |
| 浏览器连接正在运行的开发引擎 | `./tools/dev.ps1 bridge` |
| 前端与原生回归测试 | `./tools/dev.ps1 check` |
| 原生回归测试 | `./tools/dev.ps1 native` |
| Rust 回归测试 | `./tools/dev.ps1 rust` |
| 汉化覆盖率检查 | `./tools/dev.ps1 i18n` |

在 VS Code 中可使用 **终端 → 运行任务**。`Ctrl+Shift+B` 执行增量构建整个应用。选择 **BuffrX: 调试 C++ 引擎** 后按 `F5`，LLDB 会以开发配置启动带符号的原生引擎。现有编译参数启用了优化，部分局部变量可能被优化掉。

关闭开发版的托盘程序、编辑器和分享窗口后再构建。Ninja 和 Cargo 会复用已有产物，前端输入无变化时也会复用网页包。日常的全量构建只编译产品组件，测试工具由测试流程单独构建。若系统的 PowerShell 执行策略阻止脚本，用 `powershell -NoProfile -ExecutionPolicy Bypass -File tools/dev.ps1 engine` 的形式执行。

开发版默认使用 `data/development/` 下的配置、素材与日志，以及独立的 `buffrx-cn-development` 命名管道。首次启动采用简体中文、关闭立即开始缓冲和自动游戏捕获，并清空默认全局快捷键。可以在开发版设置中按需绑定快捷键，后续保留自行调整的设置。开发脚本关闭自动安装更新。发布版本仍通过原来的 `tools/build.ps1` 和 `tools/package.ps1` 构建。

现有 Tauri 编辑器与时间线预览使用系统级固定单实例名称，因此在测试这两个窗口之前，请关闭日常版本中对应的窗口。

## 代码导航

| 模块 | 主要入口及职责 |
| --- | --- |
| 启动和生命周期 | `src/launcher/main.cpp`、`src/engine/main.cpp`，进程初始化、窗口消息、动作队列、事件循环及关闭 |
| 协议与配置 | `src/engine/commands.cpp`、`config.cpp`、`protocol_commands.h`，JSON 请求、事件、设置迁移和引擎状态 |
| 捕获与编码 | `obs_host.cpp`、`capture_enum.cpp`、`game_watch.cpp`、`obs_host_controller.cpp`、`encoder_settings.cpp`，libobs 生命周期、采集源、编码器选择与恢复 |
| 音频 | `audio_auto.cpp`、`audio_routing.cpp`、`audio_watch.cpp`、`process_audio_source.cpp`，应用音频、音频路由和 WASAPI |
| 回放缓冲 | `ring_output.cpp`、`ring_disk.cpp`、`ring_*` 头文件、`buffer_watch.cpp`，包保留、磁盘缓存、保存和回放完整性 |
| 时间线和媒体文件 | `session_store.cpp`、`library*.cpp`、`media*.cpp`、`stitch_plan.cpp`，会话、文件索引、切片、导出 |
| 原生控制界面 | `src/engine/ui/`，ImGui/D3D11 主面板、设置、音频混音器、托盘 |
| 编辑器宿主 | `src-tauri/src/main.rs`、`pipe.rs`、`media.rs`、`timeline_window.rs`，WebView2 与引擎通信、媒体和窗口管理 |
| 前端 | `ui/src/views/`、`ui/src/lib/`、`ui/src/timeline/`，React 编辑器、预览及时间线播放器 |
| 分享 | `src/engine/share.cpp`、`link.cpp`、`src-share/src/main.rs`，分享任务、链接及 iroh/QUIC 辅助进程 |
| 中文翻译 | `src/shared/i18n*.{h,cpp,inc}`、`ui/src/lib/i18n*.ts`，原生和 Web 字典 |
| 稳定性诊断 | `crash_log.cpp`、`libobs_guard.cpp`、`driver_fault.h`、`recovery_policy.h`、`tools/` 中的 soak、probe 及 e2e 脚本 |

上表中省略路径的 C++ 模块位于 `src/engine/`。协议以 [docs/protocol.md](docs/protocol.md) 为准，贡献流程见 [CONTRIBUTOR_AGENT.md](CONTRIBUTOR_AGENT.md)。引擎持有应用的权威状态，UI 复用已有命令和锁机制。

## 稳定性维护

1. 在开发版重现问题，并记录触发步骤、日志、配置、GPU 驱动、捕获模式与编码器。
2. 优先检查 `data/development/logs/engine.log`（引擎保留的警告和错误）、`console.err.log`（最近一次开发启动的详细输出）及 `ui.log`（编辑器宿主），再根据命令、事件或日志文本定位调用链。
3. 为可重复的逻辑错误增加或修正对应回归检查。前端测试位于 `ui/src/`、`ui/tests/`，C++ 测试位于 `tests/`，Rust 测试位于两个 crate 内。
4. 修改捕获、GPU、编码器或音频设备后做真实硬件验证。`tools/preflight.ps1 -Quick -SkipBuild` 是单独的集成测试流程，会启动录屏及进行采集校验。当前 fork 缺少 `tools/probe-lib.ps1`、`tools/probe-guard.ps1`、`tools/acceptance.ps1`、`tools/soak-probe.ps1` 等集成测试依赖，应先恢复它们再运行相关探针。

`ffprobe` 和 `ffmpeg` 的独立诊断版位于 `work/toolchain/ffmpeg-cli/ffmpeg-9.0.2-essentials_build/bin/`。VS Code 的项目终端已配置其 PATH 与 `BUFFRX_FFPROBE`，可以直接用 `ffprobe` 检查录屏文件。两个 CLI 只用于开发诊断，应用仍链接 OBS 附带的 FFmpeg 库。

`tools/stability-soak.ps1` 是独立的实际录屏验证，可在固定的模拟游戏画面上记录持续捕获状态、帧率、进程内存、CPU 时间和回放文件完整性。先构建引擎，再用 `work/toolchain.json` 中的 CMake 构建 `buffrx-present-loop` 目标。在仓库根目录运行 `./tools/stability-soak.ps1 -Seconds 1800 -Mode window -Timeline` 可进行 30 分钟的录屏与时间轴测试。加入 `-Freeze` 可注入一次短暂的图形线程停顿，加入 `-MediaLoad` 可同时生成时间轴缩略图和波形并验证查询与剪辑保存仍能完成。样本和录屏保留在 `work/stability-soak/` 中。测试窗口需要可见。

## 重新安装依赖

仓库锁定 LLVM-MinGW、CMake、Ninja、Rust、OBS 以及 SDK，前端依赖由 npm lockfile 固定。如果在新机器开发，或上游修改了锁定版本，请先安装 Node.js，再执行 `./tools/dev.ps1 setup` 和 `./tools/dev.ps1 build`。详细安装过程见 [DEVELOPMENT.md](DEVELOPMENT.md)。`setup` 会重建暂存的运行库，日常修改无需执行。仅前端 lockfile 变化时执行 `npm ci --prefix ui`。
