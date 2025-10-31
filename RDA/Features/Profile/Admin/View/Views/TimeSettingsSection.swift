import SwiftUI

struct TimeSettingsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    // Accordion control injected from parent to ensure single-open behavior
    @Binding var expandedSection: String?

    // Time states
    @State private var startTime: Date = {
        var comps = DateComponents(); comps.hour = 8; comps.minute = 0
        return Calendar.current.date(from: comps) ?? Date()
    }()
    @State private var endTime: Date = {
        var comps = DateComponents(); comps.hour = 17; comps.minute = 0
        return Calendar.current.date(from: comps) ?? Date()
    }()
    @State private var breakStartTime: Date = {
        var comps = DateComponents(); comps.hour = 12; comps.minute = 0
        return Calendar.current.date(from: comps) ?? Date()
    }()
    @State private var breakEndTime: Date = {
        var comps = DateComponents(); comps.hour = 13; comps.minute = 30
        return Calendar.current.date(from: comps) ?? Date()
    }()
    // Picker visibility
    @State private var showStartPicker: Bool = false
    @State private var showEndPicker: Bool = false
    @State private var showBreakStartPicker: Bool = false
    @State private var showBreakEndPicker: Bool = false
    // Selection flags for display
    @State private var hasStart: Bool = true
    @State private var hasEnd: Bool = true
    @State private var hasBreakStart: Bool = true
    @State private var hasBreakEnd: Bool = true
    // Break enable toggle
    @State private var isBreakEnabled: Bool = true

    var body: some View {
        DropDownMenu(
            isExpanded: Binding(get: { expandedSection == "time" }, set: { expandedSection = $0 ? "time" : nil }),
            hint: "Set Time Settings",
            icon: "time",
            policyInfo: "You can set time settings",
            content: {
                VStack(alignment: .leading, spacing: 16){
                    HStack(spacing: 16){
                        VStack(alignment: .leading, spacing: 8){
                            Text(languageManager.localizedString(forKey: "Start time"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $startTime, isSelectedTime: $hasStart, showTimePicker: $showStartPicker)
                        }
                        VStack(alignment: .leading, spacing: 8){
                            Text(languageManager.localizedString(forKey: "End Time"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $endTime, isSelectedTime: $hasEnd, showTimePicker: $showEndPicker)
                        }
                    }
                    HStack{
                        VStack(alignment: .leading, spacing: 4){
                            Text(languageManager.localizedString(forKey: "Break time"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            Text(languageManager.localizedString(forKey: "Enable lunch break tracking"))
                                .foregroundStyle(.secondary)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        }
                        Spacer()
                        Toggle("", isOn: $isBreakEnabled)
                            .labelsHidden()
                    }
                    HStack(spacing: 16){
                        VStack(alignment: .leading, spacing: 8){
                            Text(languageManager.localizedString(forKey: "Break Start"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $breakStartTime, isSelectedTime: $hasBreakStart, showTimePicker: $showBreakStartPicker)
                                .opacity(isBreakEnabled ? 1 : 0.4)
                                .allowsHitTesting(isBreakEnabled)
                        }
                        VStack(alignment: .leading, spacing: 8){
                            Text(languageManager.localizedString(forKey: "Break End"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $breakEndTime, isSelectedTime: $hasBreakEnd, showTimePicker: $showBreakEndPicker)
                                .opacity(isBreakEnabled ? 1 : 0.4)
                                .allowsHitTesting(isBreakEnabled)
                        }
                    }
                }
                .overlay{
                    ZStack{
                        if showStartPicker {
                            Color.black.opacity(0.25).ignoresSafeArea()
                            TimePickerPopup(isPresented: $showStartPicker, selectedTime: $startTime, isSelectedTime: $hasStart)
                                .padding(24)
                        }
                        if showEndPicker {
                            Color.black.opacity(0.25).ignoresSafeArea()
                            TimePickerPopup(isPresented: $showEndPicker, selectedTime: $endTime, isSelectedTime: $hasEnd)
                                .padding(24)
                        }
                        if showBreakStartPicker {
                            Color.black.opacity(0.25).ignoresSafeArea()
                            TimePickerPopup(isPresented: $showBreakStartPicker, selectedTime: $breakStartTime, isSelectedTime: $hasBreakStart)
                                .padding(24)
                        }
                        if showBreakEndPicker {
                            Color.black.opacity(0.25).ignoresSafeArea()
                            TimePickerPopup(isPresented: $showBreakEndPicker, selectedTime: $breakEndTime, isSelectedTime: $hasBreakEnd)
                                .padding(24)
                        }
                    }
                }
            }
        )
    }
}


