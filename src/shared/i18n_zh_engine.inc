// Engine notices: strings main.cpp, platform.cpp and toast.cpp put on a card or in a box.
// Included inside kTranslations; entries are {"English", "中文"},
//
// Every key the header does not carry yet lives here. The rest of what the tray menu, the
// notification cards, the message boxes and the editor toasts show is already in i18n_zh.h.

// Tray menu rows (platform.cpp, show_tray_menu). The panel's buttons are "RECORD" / "STOP RECORDING";
// the menu passes title case, which is a different key.
{"Record", "开始录制"},
{"Stop recording", "停止录制"},
// The patterned quick-clip row: trf("Quick clip \xC2\xB7 {0}s", {seconds}). The key holds the decoded
// middle dot (U+00B7), which is the byte pair the source spells out.
{"Quick clip · {0}s", "快速保存 · {0} 秒"},

// The panel's own toast tag, lower case (ui_widgets.cpp draw_toasts); toast.cpp passes upper case.
{"alert", "警告"},
{"done", "完成"},
{"info", "信息"},

// Recovery notices from the capture watchdog.
{"Your memory is nearly full", "内存接近不足"},
{"Close some programs. If memory runs out, buffering may stop.", "请关闭部分程序。内存耗尽时缓冲可能停止。"},
{"Buffer restarted", "缓冲已恢复"},
{"The capture froze; BuffrX restarted it", "捕获曾卡死，BuffrX 已恢复缓冲。"},
{"It stopped on its own and BuffrX started it again", "缓冲意外停止，BuffrX 已重新启动。"},
{"The capture froze. The buffer starts again when it answers.", "捕获已卡死，恢复画面后将自动启动缓冲。"},
{"Buffer stopped", "缓冲已停止"},
{"Game released so it stays responsive. Start the buffer again.", "已解除游戏捕获以保持游戏响应。请重新启动缓冲。"},
