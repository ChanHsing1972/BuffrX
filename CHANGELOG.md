# Changelog / 更新日志

## v0.6.2

### 简体中文

本版本是 BuffrX 汉化 Fork 的首个正式发布版，重点维护后台游戏录制的稳定性、资源占用、Windows 桌面交互和长时间轴剪辑性能。包含简体中文界面及安装向导。

#### 录制稳定性与性能

- 改善缓冲异常停止、输出帧停滞以及图形线程卡住时的自动恢复。长时间无响应时增加带重启频率限制的引擎恢复机制。
- 监控系统可用内存，内存压力较大时动态降低回放缓冲的 RAM 预算，优先利用磁盘缓存，并在内存恢复后还原预算。减少重复低内存通知。
- 为回放封装子进程增加写入和退出超时，避免保存操作永久阻塞。改善保存请求、恢复过程和编码器切换的状态协调。
- 减少重复的游戏捕获 Hook 尝试、异常日志和后台任务开销，补充独立的输出、渲染与编码帧率统计。

#### 时间轴、剪辑与素材安全

- 打开时间轴剪辑器时直接使用已录制的分片并批量探测媒体信息，省去整段预先合并。限制后台缩略图、响度与媒体请求的并发及内存使用。
- 修复音轨缓存清理可能误删无关音频文件的问题，限制探测和缓存输出路径。
- 加强会话 ID、录像分片路径与重解析点检查。改善索引写入失败时的重试、磁盘清理事务和中断后恢复，增加待发布分片的持久化边界记录。
- 新的即时回放、连续录制、截图及时间轴导出默认采用识别到的游戏或捕获窗口名称作为前缀，兼顾中文文件名。避免重复的首个游戏标记。

#### 窗口与后台响应

- 主窗口支持双向调整大小、最大化、还原；时间轴可正常切换窗口，并显示在任务栏中。
- 改善剪辑重命名时的键盘焦点恢复及中英文输入稳定性。
- 隔离 IPC 事件分发与媒体请求，加上管道写入超时、分享任务限制和 OBS 音频任务调度，降低后台通信与设备变化造成卡死的风险。

#### 开发、安装与更新

- 配置独立开发数据目录、开发脚本与固定工具链，新增可重复的模拟录制、媒体负载和故障注入测试。
- 修复增量构建、Windows 版本资源、安装器中文语言包及 WebView2 引导程序的验证问题。GitHub Actions 生成 Windows x64 安装包、便携 ZIP 和 SHA-256 校验文件。
- 更新检查指向本 Fork，标准构建默认关闭自动安装更新。新增简体中文 README 及中英文切换入口。

#### 验证情况

- 完成 Windows 全量构建、C++ 原生回归检查、Rust 测试和 React 剪辑器检查。
- 1080p / 60 FPS 模拟录制测试覆盖图形线程暂停后的缓冲恢复、回放文件可读性及时间轴生成。
- 使用真实录制的 180 个时间轴分片，剪辑器加载完成约需 10.8 秒。验证了窗口缩放、最大化、时间轴层级及默认文件命名。
- 本版安装包与便携版均通过本地打包及启动检查。实际大型游戏的长时间录制、显存压力和帧率影响仍需在真实游戏环境中持续验证。

#### 下载

- `BuffrX-Setup.exe` · Windows x64 安装包，支持简体中文安装向导。
- `BuffrX-0.6.2.zip` · Windows x64 便携版，解压后运行 `BuffrX.exe`。
- `SHA256SUMS-release.txt` · 发布文件的 SHA-256 校验值。

---

### English

This is the first official release of the Chinese-localized BuffrX fork, focused on stable background game recording, resource usage, standard Windows window behavior, and editing performance for long Timeline sessions. It includes the Simplified Chinese interface and installer.

#### Recording stability and performance

- Improved automatic recovery when buffering stops unexpectedly, output frames stall, or the graphics thread freezes. Added engine recovery for persistent hangs with restart backoff.
- Added adaptive replay-buffer memory budgeting under system memory pressure, with earlier disk spilling and budget restoration after recovery. Reduced repeated low-memory notifications.
- Added write and exit deadlines for replay muxer processes. Improved coordination between clip-save requests, recovery and encoder switching.
- Reduced repeated game-capture hook attempts, exception logging and background work. Added separate output, rendering and encoder frame-rate metrics.

#### Timeline, editor and media safety

- Open Timeline sessions directly from existing recording segments, with batched media probing instead of a full preliminary remux. Bounded background thumbnail, loudness and media-request work.
- Fixed audio-cache cleanup that could delete unrelated audio files. Restricted probe and cache output paths.
- Strengthened session ID, recording path and reparse-point validation. Improved index retry, retention transactions and interrupted-session recovery, with durable records of pending segment boundaries.
- New replays, recordings, screenshots and Timeline exports use the detected game or capture-window name as their default prefix, including Chinese filenames. Prevented duplicate initial game markers.

#### Windows interface and responsiveness

- The main window supports resizing in both dimensions, maximizing and restoring. The Timeline participates in normal window switching and the taskbar.
- Improved keyboard-focus recovery and Chinese/English input when renaming clips.
- Isolated IPC event dispatch and background media requests, added pipe-write deadlines and sharing limits, and supplied OBS audio task dispatch to reduce hangs during background communication and device changes.

#### Development, installation and updates

- Added an isolated development data directory, streamlined development scripts, a pinned toolchain and repeatable capture, media-load and fault-injection checks.
- Fixed incremental build and Windows resource versioning, Simplified Chinese installer dependencies, and WebView2 bootstrapper verification. GitHub Actions builds the Windows x64 installer, portable ZIP and SHA-256 checksum file.
- Update checks target this fork. Automatic update installation is disabled in the standard build. Added a Simplified Chinese README with an English/Chinese language switch.

#### Validation

- Completed the full Windows build, native C++ regression checks, Rust tests and React editor checks.
- Exercised 1080p / 60 FPS synthetic game capture, buffer recovery after a graphics-thread pause, playable replays and Timeline recording.
- Loading a real recorded Timeline with 180 segments into the editor took approximately 10.8 seconds. Verified main-window resizing/maximizing, Timeline window stacking and default recording names.
- The release installer and portable package passed local packaging and startup checks. Long-duration recording, VRAM pressure and game frame-rate impact still require continued validation in real games.

#### Downloads

- `BuffrX-Setup.exe` — Windows x64 installer with a Simplified Chinese setup option.
- `BuffrX-0.6.2.zip` — Windows x64 portable package. Extract and run `BuffrX.exe`.
- `SHA256SUMS-release.txt` — SHA-256 checksums of the release assets.
