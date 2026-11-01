#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <utility>

namespace takeoff::pinyin {
namespace detail {
#include "pinyin_data.inc"
}

constexpr bool IsHan(wchar_t ch) {
    return (ch >= 0x3400 && ch <= 0x4dbf) || (ch >= 0x4e00 && ch <= 0x9fff) ||
        (ch >= 0xf900 && ch <= 0xfaff);
}

inline const char* Reading(wchar_t ch) {
    uint16_t offset = 0;
    if (ch >= 0x3400 && ch <= 0x9fff) offset = detail::kUnifiedReadings[ch - 0x3400];
    else if (ch >= 0xf900 && ch <= 0xfaff) offset = detail::kCompatibilityReadings[ch - 0xf900];
    return offset ? detail::kSyllables + offset : nullptr;
}

struct Keys {
    std::wstring full;
    std::wstring initials;
};

// Called once per indexed application, never per candidate per keystroke.
// Names without Han readings return empty keys without allocating strings.
inline Keys BuildKeys(std::wstring_view normalizedName) {
    bool hasReading = false;
    for (wchar_t ch : normalizedName) {
        if (Reading(ch)) { hasReading = true; break; }
    }
    if (!hasReading) return {};
    Keys keys;
    keys.full.reserve(normalizedName.size() * 3);
    keys.initials.reserve(normalizedName.size());
    for (wchar_t ch : normalizedName) {
        if (const char* reading = Reading(ch)) {
            keys.initials.push_back(static_cast<wchar_t>(*reading));
            for (const char* p = reading; *p; ++p) keys.full.push_back(static_cast<wchar_t>(*p));
        } else {
            keys.full.push_back(ch);
            keys.initials.push_back(ch);
        }
    }
    return keys;
}
} // namespace takeoff::pinyin
