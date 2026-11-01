#pragma once

#include <cstdint>
#include <string_view>

namespace leanlauncher::appearance {

enum class Language : uint32_t { English = 0, Chinese = 1 };
enum class Theme : uint32_t { Dark = 0, Light = 1 };

constexpr Language LanguageFromValue(uint32_t value) {
    return value == 1 ? Language::Chinese : Language::English;
}
constexpr Theme ThemeFromValue(uint32_t value) {
    return value == 1 ? Theme::Light : Theme::Dark;
}

// Only UI copy is passed here. App names, paths, queries and user-defined
// labels are never translated. Static storage adds no per-window heap cache.
struct Translation { std::wstring_view english, chinese; };
inline constexpr Translation kTranslations[] = {
#include "translations.inc"
};

inline std::wstring_view Translate(Language language, std::wstring_view english) {
    if (language != Language::Chinese) return english;
    // Sorted static catalog: no allocations and logarithmic lookup per label.
    size_t begin = 0, end = sizeof(kTranslations) / sizeof(kTranslations[0]);
    while (begin < end) {
        const size_t middle = begin + (end - begin) / 2;
        const auto& entry = kTranslations[middle];
        if (entry.english < english) begin = middle + 1;
        else if (english < entry.english) end = middle;
        else return entry.chinese;
    }
    return english;
}

} // namespace leanlauncher::appearance
