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
