# Untranslated Strings Found in Codebase

This document lists all hardcoded strings that need to be translated and added to the localization files.

## Missing Localization Keys

### 1. Profile Admin View (ProfileAdminView.swift)
- **Key**: `"set_rule"`
  - **English**: "Set rule"
  - **Khmer**: "កំណត់ច្បាប់"
  - **Korean**: "규칙 설정"

- **Key**: `"sign_out"`
  - **English**: "Sign out"
  - **Khmer**: "ចាកចេញ"
  - **Korean**: "로그아웃"

### 2. Setting Section (SettingSection.swift)
- **Key**: `"open_settings"`
  - **English**: "Open Settings"
  - **Khmer**: "បើកការកំណត់"
  - **Korean**: "설정 열기"

- **Key**: `"notifications_disabled"`
  - **English**: "Notifications Disabled"
  - **Khmer**: "ការជូនដំណឹងត្រូវបានបិទ"
  - **Korean**: "알림 비활성화됨"

- **Key**: `"notifications_disabled_message"`
  - **English**: "Notifications are disabled for this app. Please enable them in Settings to receive reminders."
  - **Khmer**: "ការជូនដំណឹងត្រូវបានបិទសម្រាប់កម្មវិធីនេះ។ សូមបើកវានៅក្នុងការកំណត់ដើម្បីទទួលបានការរំលឹក។"
  - **Korean**: "이 앱의 알림이 비활성화되어 있습니다. 알림을 받으려면 설정에서 활성화하세요."

- **Key**: `"set_location"`
  - **English**: "Set Location"
  - **Khmer**: "កំណត់ទីតាំង"
  - **Korean**: "위치 설정"

- **Key**: `"change_location"`
  - **English**: "Change location"
  - **Khmer**: "ប្តូរទីតាំង"
  - **Korean**: "위치 변경"

### 3. Form Download Excel (FormDownloadExcell.swift)
- **Key**: `"export_as_excel"`
  - **English**: "Export as Excel"
  - **Khmer**: "នាំចេញជា Excel"
  - **Korean**: "Excel로 내보내기"

- **Key**: `"leave"`
  - **English**: "Leave"
  - **Khmer**: "ឈប់សម្រាក"
  - **Korean**: "휴가"

## Files That Need Updates

### Localization Files to Update:
1. `/RDA/Resources/Localization/en.lproj/Localizable.strings`
2. `/RDA/Resources/Localization/km.lproj/Localizable.strings`
3. `/RDA/Resources/Localization/ko.lproj/Localizable.strings`

### Code Files That Need Updates:
1. `RDA/Features/Profile/Views/Section/SettingSection.swift` - Replace hardcoded strings with localization keys
2. `RDA/Features/Profile/Admin/View/Views/FormDownloadExcell.swift` - Already uses localization, but needs "export_as_excel" and "leave" keys added

## Summary

**Total missing keys found: 8**

### ✅ Completed Actions:

1. **Added all 8 missing translation keys to all three localization files:**
   - `en.lproj/Localizable.strings` (English)
   - `km.lproj/Localizable.strings` (Khmer)
   - `ko.lproj/Localizable.strings` (Korean)

2. **Updated code files to use localization:**
   - ✅ `SettingSection.swift` - Replaced all hardcoded strings with localization keys
   - ✅ `ProfileAdminView.swift` - Already using localization keys (`set_rule`, `sign_out`)
   - ✅ `FormDownloadExcell.swift` - Already using localization (keys `export_as_excel` and `leave` now added)

### Translation Keys Added:

1. `set_rule` - "Set rule" / "កំណត់ច្បាប់" / "규칙 설정"
2. `sign_out` - "Sign out" / "ចាកចេញ" / "로그아웃"
3. `open_settings` - "Open Settings" / "បើកការកំណត់" / "설정 열기"
4. `notifications_disabled` - "Notifications Disabled" / "ការជូនដំណឹងត្រូវបានបិទ" / "알림 비활성화됨"
5. `notifications_disabled_message` - Full message translated
6. `set_location` - "Set Location" / "កំណត់ទីតាំង" / "위치 설정"
7. `change_location` - "Change location" / "ប្តូរទីតាំង" / "위치 변경"
8. `export_as_excel` - "Export as Excel" / "នាំចេញជា Excel" / "Excel로 내보내기"
9. `leave` - "Leave" / "ឈប់សម្រាក" / "휴가"

**Status: ✅ All translations have been added and code has been updated!**

