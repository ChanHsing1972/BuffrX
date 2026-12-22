<div align="center">

[English](README.md) | **简体中文**

<img width="1200" height="630" alt="BuffrX" src="https://github.com/user-attachments/assets/b1595b67-0dfb-4ed2-9baa-c339d6d74705" />

&nbsp;

### 一款适用于 Windows 10 和 11 的免费开源游戏录屏与剪辑工具。

按下快捷键便可保存刚刚过去的一分钟游戏画面，随后回看、剪辑并分享。<br>
无需账户，无广告，无水印，无遥测。

&nbsp;

[![下载 Windows 版](https://img.shields.io/badge/Download-for%20Windows-ff6b2c?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/ChanHsing1972/BuffrX/releases/latest)
[![试用在线演示](https://img.shields.io/badge/Try-the%20demo-1c1e21?style=for-the-badge)](https://bulhaa1.github.io/BuffrX/)
[![官方网站](https://img.shields.io/badge/buffrx.app-website-1c1e21?style=for-the-badge)](https://buffrx.app)
[![Discord](https://img.shields.io/badge/Discord-join-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/73Js632Ba)

![版本](https://img.shields.io/github/v/release/ChanHsing1972/BuffrX?style=flat-square&color=ff6a1a)
![许可证](https://img.shields.io/badge/license-GPL--2.0--or--later-blue?style=flat-square)
![Windows 10/11](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?style=flat-square)
![永久免费](https://img.shields.io/badge/price-free%20forever-ff6a1a?style=flat-square)

<a href="https://alternativeto.net/software/buffrx/about/?utm_source=badge&utm_medium=referral" target="_blank">
  <img src="https://alternativeto.net/static/badges/badge-wide-dark.svg" alt="BuffrX | AlternativeTo" width="284" height="54" style="width: 284px; height: 54px;" />
</a>

&nbsp;

**项目状态** · 持续开发中。目前支持 Windows 10 和 11。时间轴处于测试阶段，Linux 支持在规划中。

</div>

本项目是 [BuffrX](https://github.com/bulhaa1/BuffrX) 的独立汉化 Fork，重点维护录制稳定性、Windows 桌面交互和性能。下载链接指向本仓库的发布版，维护更新见[中英文更新日志](CHANGELOG.md)。在线演示、官方网站及社区链接沿用原项目。

BuffrX 是 NVIDIA ShadowPlay、AMD ReLive、Xbox Game Bar、Steam 游戏录制以及 OBS 回放缓冲的免费替代工具，支持 NVIDIA、AMD 和 Intel 显卡。[关于 BuffrX](https://buffrx.app/about/) · [同类软件比较](https://buffrx.app/alternatives/) · [使用指南](https://buffrx.app/how-to/)

<sub>**本页目录** · [快速开始](#quick-start) · [界面展示](#see-it) · [工作原理](#how-it-works) · [功能](#features) · [快捷键](#hotkeys) · [五大原则](#the-five-pillars) · [安装](#install) · [常见问题](#faq) · [路线图](#roadmap) · [参与贡献](#contributing)</sub>

<a id="quick-start"></a>
## 快速开始

<div align="center">

| 1. 下载安装包 | 2. 运行软件 | 3. 按 `Alt+1` |
| :---: | :---: | :---: |
| **[BuffrX-Setup.exe](https://github.com/ChanHsing1972/BuffrX/releases/latest)**<br><sub>来自最新发布版</sub> | **安装并启动**<br><sub>无需注册账户，开箱即用</sub> | **在游戏中**<br><sub>保存刚过去的一分钟画面</sub> |

</div>

想先体验？[在浏览器中试用原项目的在线演示](https://bulhaa1.github.io/BuffrX/)，无需安装。

<a id="what-it-is"></a>
## BuffrX 是什么

BuffrX 将刚过去的几分钟游戏画面持续保存在缓冲区中。当精彩时刻发生时，按下 **Alt+1** 即可保存。随后，你可以剪辑视频、发送给朋友或发布到 Discord，所有操作都能在同一款软件中完成。

BuffrX 的诞生源于配置 OBS 的繁琐，它希望用一个小巧的应用简化游戏录屏。

| 轻松上手 | 精简轻量 | 真正免费 |
| :--- | :--- | :--- |
| 安装后，在游戏中按 `Alt+1` 即可保存，无需额外配置。 | 缓冲时保持较低的内存与 CPU 占用，无需另外安装录制软件。 | 基于 GPL 许可证开源，无需账户、无试用限制、无付费版本。 |

**BuffrX 的特色**

| 回看任意时刻 | 电脑间直接分享 | 应用独立音轨 | 手柄全面控制 |
| :--- | :--- | :--- | :--- |
| **时间轴**（`Alt+4`）可保留最长 2 小时的游戏画面。拖动回看、查看声音强度、添加标记，并从任意位置保存剪辑。 | **BuffrX 链接**加密传输且有有效期。最大 2 GB 的视频可直接从你的电脑发送给朋友，无需预先上传。 | 启用按应用采集后，游戏、语音聊天和音乐可以分别录入**独立音轨**。 | **所有操作**都支持手柄组合键，也可以用手柄浏览软件界面。 |

<a id="see-it"></a>
## 界面展示

<div align="center">

![BuffrX 主界面：保存、录制、截图和完整的素材库](assets/panel.webp)

<sub>主界面 · 在一个窗口内保存剪辑、录制、截图和浏览素材库。</sub>

&nbsp;

![内置播放器预览视频](assets/clip-preview.webp)

<sub><b>内置预览。</b> 直接在 BuffrX 中打开视频与截图，播放、拖动进度、逐帧查看，随后即可剪辑、分享、复制、重命名或删除。</sub>

&nbsp;

![BuffrX 剪辑器](assets/editor.webp)

<sub>剪辑器 · 直接在 BuffrX 中裁剪时长、分割、裁剪画面和导出。</sub>

&nbsp;

![BuffrX 时间轴](assets/timeline.webp)

<sub>时间轴（测试版）· 持续保留游戏画面，随时回看、添加标记与保存剪辑。</sub>

&nbsp;

![视频设置：从低到最高画质，也可以自定义码率](assets/settings.webp)

<sub><b>画质自由选择。</b> 从低到最高画质，或自定义码率、编码格式、编码器和帧率。更改某些编码设置时会重新启动编码器并清空缓冲。</sub>

&nbsp;

<table>
<tr>
<td align="center"><img src="assets/share.webp" alt="BuffrX 分享面板：复制链接" width="420" height="511"></td>
<td align="center"><img src="assets/share-discord.webp" alt="BuffrX 分享面板：压缩视频以满足 Discord 限制" width="420" height="511"></td>
</tr>
<tr>
<td align="center"><sub><b>BuffrX 链接。</b> 复制链接后，视频直接从你的电脑发送给朋友。</sub></td>
<td align="center"><sub><b>复制或发布至 Discord。</b> 将视频压缩至上传大小限制，无需 Nitro。</sub></td>
</tr>
</table>

</div>

<details>
<summary><b>观看宣传视频（30 秒）</b></summary>

&nbsp;

<div align="center">

[<img src="assets/trailer.gif" alt="BuffrX 宣传视频" width="100%">](https://github.com/bulhaa1/BuffrX/raw/main/assets/trailer.mp4)

[观看高清宣传视频](https://github.com/bulhaa1/BuffrX/raw/main/assets/trailer.mp4)

</div>
</details>

<a id="how-it-works"></a>
## 工作原理

```mermaid
flowchart LR
  G([游戏]) -- 采集 --> B["循环缓冲<br/>30 秒至 5 分钟"]
  G -. 可选 .-> T["时间轴（测试版）<br/>最长 2 小时"]
  B -- "Alt+1" --> C(["视频剪辑"])
  T -- "选择精彩时刻" --> C
  C --> E["剪辑器<br/>裁剪、分割、拼接"]
  E --> S{"分享"}
  C --> S
  S --> L["BuffrX 链接<br/>电脑间加密传输"]
  S --> D["Discord<br/>压缩至上传限制"]
  S --> F["本地 MP4 文件"]
  classDef ember fill:#ff6b2c,stroke:#ff6b2c,color:#140a04;
  class C ember;
```

点击 **分享** 之前，所有素材都保留在你的电脑上。传输过程无需 BuffrX 自有的服务器中转。

<a id="features"></a>
## 功能

### 采集与录制

- **即时回放和录制。** 保留过去 30 秒至 5 分钟的游戏画面（也支持自定义时长），或者根据需要进行不定时长的连续录制。录制时可同时开启或关闭回放缓冲。
- **时间轴（测试版）。** 持续保留最长 2 小时的游戏录像，拖动回看并选择任意时刻保存。
- **自动检测游戏。** 启动全屏游戏时自动切换捕获目标，退出游戏后切回屏幕。识别到捕获目标时，剪辑按游戏归类并命名。
- **支持各类 GPU 与编码格式。** NVIDIA、AMD 或 Intel，支持 H.264、HEVC 和 AV1。显卡不支持 AV1 时可使用 H.264。
- **自动调节编码负载。** 当 GPU 无法及时编码所有帧时，BuffrX 会调整编码设置以减少丢帧。
- **自定义声音混合。** 桌面音频和麦克风拥有独立音轨、音量和静音设置。启用按应用采集后，游戏、语音聊天、音乐等应用可分别录入独立音轨。

### 剪辑与分享

- **内置剪辑器。** 裁剪时长、分割、裁剪画面、拼接与导出视频。截图支持画笔、箭头、文本、裁剪以及模糊遮挡。
- **内置预览。** 在主界面直接打开视频或截图。可播放视频、拖动进度以及缩放图片。
- **链接分享。** 支持最大 2 GB 的原画质视频直接在电脑之间传输，无需预先上传。
- **发布至 Discord。** 将视频压缩至上传大小限制，无需订阅 Nitro。

### 个性化设置

- **性能模式。** 采用较轻量的设置，适合竞技游戏，也能仅对指定游戏自动启用。
- **配置方案。** 为排位赛和休闲游戏分别保存配置，一键切换。
- **手柄支持。** 使用手柄保存剪辑、截图和录制，也可以浏览软件界面。
- **十四种主题**，涵盖深色与浅色风格。

<a id="hotkeys"></a>
## 快捷键

| 操作 | 键盘 | 手柄 |
| :--- | :---: | :---: |
| 保存剪辑（缓冲区最近一段录像） | `Alt+1` | `LB+RB` |
| 快速剪辑（最近 20 秒或自定义时长） | `Ctrl+Alt+1` | *自定义* |
| 截图 | `Alt+2` | `LS+RS` |
| 开始或停止录制 | `Alt+3` | `View+Menu` |
| 打开时间轴 | `Alt+4` | *自定义* |
| 添加标记 | `Alt+5` | *自定义* |
| 显示或隐藏主面板 | `Alt+X` | `Y+View` |

所有快捷键均可在设置中更改，并且每个操作都可以绑定手柄组合键。标为 *自定义* 的操作可按个人习惯绑定。

<a id="the-five-pillars"></a>
## 五大设计原则

BuffrX 的每项改动都应符合以下五项原则。

| | 原则 | 含义 |
| :-: | :--- | :--- |
| **1** | **轻量** | 尽量减少缓冲对游戏的影响，通过独立引擎和显卡硬件编码器录制。关闭缓冲后尽量避免 GPU 工作。仅打开编辑器时运行 WebView，也不附带第二套 FFmpeg。 |
| **2** | **低干扰** | 窗口隐藏时停止界面绘制。全局快捷键按需监听。只有用户创建的 BuffrX 分享链接处于活动状态时，分享辅助进程才监听连接。 |
| **3** | **保护隐私** | 无账户、无遥测、无分析、无自动崩溃上报。联网用于用户主动分享及每日版本检查。 |
| **4** | **简洁** | 一套配置、一个录制引擎、一套快捷键。高级设置集中在可展开区域，避免干扰日常使用。 |
| **5** | **功能强大** | 设置可控制编码格式、硬件编码器、画质等级、优先保证时长的码率预算、每轨音频以及自动恢复停止缓冲的看门狗机制。 |

<a id="private-by-design"></a>
## 隐私优先

| 无账户 | 无遥测 | 素材属于你 | 支持离线 | 无自有传输服务器 |
| :--- | :--- | :--- | :--- | :--- |
| 无需注册。 | 没有分析代码。 | 存储在本地磁盘，按游戏归类。 | 录制和剪辑无需互联网。 | 分享时在电脑之间加密传输。 |

每日更新检查会查询本 Fork 的发布版本。标准构建默认关闭自动安装更新。只有用户创建的 BuffrX 分享链接处于活动状态时，分享辅助进程才监听连接。

<a id="install"></a>
## 安装

1. 打开 [最新发布版](https://github.com/ChanHsing1972/BuffrX/releases/latest)，下载 **`BuffrX-Setup.exe`**。同时提供 ZIP 便携版。
2. 运行安装程序。
3. 在游戏中按 `Alt+1`。

> **“Windows 已保护你的电脑”提示？** 早期发布版可能尚未进行代码签名。请通过本仓库 Releases 获取安装包并核对提供的 SHA-256 校验值，确认来源后可选择“更多信息”，再选择“仍要运行”。源码公开，可自行审查软件行为。

| 系统要求 | |
| :--- | :--- |
| **操作系统** | Windows 10 或更新版本，64 位 |
| **处理器** | 64 位 x86 处理器 |
| **内存** | 原项目给出的最低要求为 512 MB RAM；实际使用量随游戏与录制设置变化 |
| **显卡** | 支持 Windows 及相应编码器的 GPU |
| **存储空间** | 程序约 80 MB，另需录像存储空间 |

<a id="faq"></a>
## 常见问题

<details>
<summary><b>真的免费吗？有没有隐藏收费？</b></summary>
完全免费，基于 GPL 许可证开源，无账户、无试用限制、无付费版本。原项目网站上的“Premium”属于玩笑。
</details>

<details>
<summary><b>会影响游戏帧率吗？</b></summary>
BuffrX 使用独立录制引擎和显卡的硬件编码器，尽量降低资源占用。性能模式可以进一步降低影响。实际游戏帧率损耗须在相应硬件和游戏中进行测量。
</details>

<details>
<summary><b>支持 AMD 和 Intel 显卡吗？</b></summary>
支持。BuffrX 使用显卡的硬件编码器，包括 NVIDIA NVENC、AMD AMF、Intel QSV，并在硬件支持的情况下使用 H.264、HEVC 和 AV1。
</details>

<details>
<summary><b>朋友需要安装 BuffrX 才能接收分享的视频吗？</b></summary>
需要（软件免费）。视频在电脑间直接传输，因此接收方可以看到发送方的 IP 地址。请仅与可信的人分享链接。链接有效期为 1 至 24 小时，点击 <b>停止</b> 可立即终止分享。
</details>

<details>
<summary><b>会收集我的数据吗？</b></summary>
不会。无需账户，无遥测、无分析、无自动崩溃上报。
</details>

<a id="roadmap"></a>
## 路线图

以下为原项目的功能路线图，可供参考。

| 已提供 | 计划中 | 更远的想法 |
| :--- | :--- | :--- |
| 保存剪辑、录制与截图 | Linux | HDR 与 10 位色深 |
| 时间轴（测试版） | 收藏 | 通过浏览器观看分享链接 |
| 内置剪辑器 | 排序与筛选 | 更多音频源 |
| 快速分享与 Discord | 预览中按住实现 2 倍速 | 在剪辑器中添加字幕 |
| 更短的分享链接 | | 自定义音效 |
| 手柄支持 | | |
| 十四种主题 | | |

<a id="build-from-source"></a>
## 从源码构建

<details>
<summary>BuffrX 将 libobs 直接链接到原生引擎，避免将 Electron、Node 和第二套 FFmpeg 作为应用运行时。</summary>

&nbsp;

`BuffrX.exe` 启动 `buffrx-engine.exe`，由引擎承载软件的核心功能。libobs 33.0.1 在同一进程中运行（图像采集、音频、编码器、回放缓冲、录制、时间轴），同时负责托盘、快捷键、分享和采用 Dear ImGui 绘制的控制面板。剪辑器、视频预览和时间轴预览仅在需要时启动独立的 WebView2 进程。

参阅 [中文 Windows 开发指南](DEVELOPMENT_CN.md) 或 [原英文开发指南](DEVELOPMENT.md)，了解环境配置、检查与运行方式。根据改动选择文档、剪辑器或原生逻辑检查。需要测试完整软件时，再执行 Windows 全量构建。最小原生逻辑测试无需下载 OBS 或使用 GPU。构建工具位于 `work/`，不需要安装 Visual Studio。

```text
src/engine/       libobs 宿主：配置、采集、编码器、回放、时间轴、素材库、协议、托盘
src/engine/ui/    主面板、设置、快捷面板与托盘菜单（Dear ImGui）
src/launcher/     BuffrX.exe：检查程序包并启动引擎
src-share/        buffrx-share.exe（Rust、iroh）：在链接有效时运行的分享辅助进程
src-tauri/, ui/   剪辑器、视频预览与时间轴预览（Tauri + React）
tools/            环境配置、构建、打包与探针脚本
```

</details>

<a id="contributing"></a>
## 参与贡献

BuffrX 是开源项目，欢迎参与完善它。可以分享创意，修复使用中发现的问题，或实现你希望使用的功能。

欢迎首次参与开源的贡献者。修复小问题、完善文档、测试和反馈都很有帮助，也欢迎创建草稿 PR 逐步完善改动。

有改进 BuffrX 的想法？可在 [原项目创意讨论区](https://github.com/bulhaa1/BuffrX/discussions/categories/ideas) 分享。

- 阅读 [贡献指南](CONTRIBUTING.md) 了解入门流程。
- 在 [原项目问答区](https://github.com/bulhaa1/BuffrX/discussions/categories/q-a) 提问或查找答案。
- 在 [本 Fork 的 Issues](https://github.com/ChanHsing1972/BuffrX/issues) 报告可复现的问题，或在 [原项目 Issues](https://github.com/bulhaa1/BuffrX/issues) 讨论上游行为。
- 使用 [开发指南](DEVELOPMENT_CN.md) 构建和验证改动。
- 参阅 [Linux 开发指南](DEVELOPMENT_LINUX.md)，协助原生 Linux 移植。
- 使用 AI 编程助手时，可参考 [CONTRIBUTOR_AGENT.md](CONTRIBUTOR_AGENT.md)。

<a id="license"></a>
## 许可证

BuffrX 是基于 **GNU 通用公共许可证第 2 版或更新版本（GPL-2.0-or-later）** 发布的自由软件。详见 [LICENSE](LICENSE)。它链接 [OBS Studio 33.0.1](https://github.com/obsproject/obs-studio/tree/33.0.1) 的 libobs，同样采用 GPL-2.0-or-later 许可证。每个发布版在 `licenses/` 中包含第三方软件声明。

<div align="center">

<sub>如果 BuffrX 帮你留住了精彩时刻，欢迎在 GitHub 点个 Star。 &nbsp;|&nbsp; <a href="https://buffrx.app">buffrx.app</a></sub>

</div>
