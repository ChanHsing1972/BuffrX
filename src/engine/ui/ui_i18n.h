
#pragma once

#include <string_view>

namespace bx::ui::i18n
{

  // 暂时使用编译期开关，后续改为用户配置
  inline constexpr bool kChinese = true;

  // 一条翻译记录
  struct Translation
  {
    const char *en;
    const char *zh;
  };

  // 翻译字典
  inline constexpr Translation kTranslations[] = {
      {"Save clip", "保存回放"},
      {"Quick clip", "快速保存"},
      {"Screenshot", "屏幕截图"},
      {"Timeline", "时间轴"},
      {"Record", "开始录制"},
      {"Stop recording", "停止录制"},
      {"buffer limit", "缓存时长"},
      {"quick clip", "快速回放"},
      {"performance mode", "性能模式"},
      {"run", "快捷操作"},
      {"options", "录制选项"},
  };

  // 翻译函数
  inline const char *tr(const char *text)
  {
    if (!kChinese)
    {
      return text;
    }

    for (const auto &entry : kTranslations)
    {
      if (std::string_view(entry.en) == text)
      {
        return entry.zh;
      }
    }

    // 未找到翻译时，回退到原文
    return text;
  }

} // namespace bx::ui::i18n
