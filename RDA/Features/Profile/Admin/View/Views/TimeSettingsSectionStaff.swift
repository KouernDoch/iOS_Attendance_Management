//
//  TimeSettingsSectionStaff.swift
//  RDA
//
//  Created by HRD on 1/24/26.
//

import SwiftUI

struct TimeSettingsSectionStaff: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    // Accordion control injected from parent to ensure single-open behavior
    @Binding var expandedSectionStaff: String?
    
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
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
    
    // alert
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    @ObservedObject var attendanceConfigViewModel = AttendanceConfigViewModel()
    
    var body: some View {
        DropDownMenu(
            isExpanded: Binding(get: { expandedSectionStaff == "time" }, set: { expandedSectionStaff = $0 ? "time" : nil }),
            hint: languageManager.localizedString(forKey: "set_time_settings_staff"),
            icon: colorScheme == .dark ? "clockTimeLight" : "clockTimeDark",
            policyInfo: languageManager.localizedString(forKey: "you_can_set_time_settings"),
            size: 27,
            content: {
                VStack(alignment: .leading, spacing: 16){
                    HStack {
                        VStack(alignment: .leading){
                            Text(languageManager.localizedString(forKey: "start_time"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                            TimePickerLabel(labelName: "", selectedCheckInTime: $startTime, isSelectedTime: $hasStart, showTimePicker: $showStartPicker)
                        }
                        VStack(alignment: .leading){
                            Text(languageManager.localizedString(forKey: "end_time"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $endTime, isSelectedTime: $hasEnd, showTimePicker: $showEndPicker)
                        }
                    }
                    HStack{
                        VStack(alignment: .leading, spacing: 4){
                            Text(languageManager.localizedString(forKey: "break_time"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            Text(languageManager.localizedString(forKey: "enable_lunch_break_tracking"))
                                .foregroundStyle(.secondary)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        }
                        Spacer()
//                        Toggle("", isOn: $isBreakEnabled)
//                            .labelsHidden()
//                            .scaleEffect(0.8)
//                            .tint(Color.prime)
                    }
                    HStack(spacing: 16){
                        VStack(alignment: .leading){
                            Text(languageManager.localizedString(forKey: "break_start"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $breakStartTime, isSelectedTime: $hasBreakStart, showTimePicker: $showBreakStartPicker)
                                .opacity(isBreakEnabled ? 1 : 0.4)
                                .allowsHitTesting(isBreakEnabled)
                        }
                        VStack(alignment: .leading){
                            Text(languageManager.localizedString(forKey: "break_end"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            TimePickerLabel(labelName: "", selectedCheckInTime: $breakEndTime, isSelectedTime: $hasBreakEnd, showTimePicker: $showBreakEndPicker)
                                .opacity(isBreakEnabled ? 1 : 0.4)
                                .allowsHitTesting(isBreakEnabled)
                        }
                    }
                    HStack{
                        Spacer()
                        PrimaryButton(title: languageManager.localizedString(forKey: "save"),isInfinity: false, action: {
                            saveTimeSettings()
                        })
                        .alert(alertTitle, isPresented: $showAlert) {
                            Button(languageManager.localizedString(forKey: "ok")) {
                           
                            }
                        } message: {
                            Text(alertMessage)
                        }
                    }
                }
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                }
                .overlay{
                    ZStack{
                        if showStartPicker {
                            TimePickerPopup(isPresented: $showStartPicker, selectedTime: $startTime, isSelectedTime: $hasStart)
                                .padding(24)
                        }
                        if showEndPicker {
                            TimePickerPopup(isPresented: $showEndPicker, selectedTime: $endTime, isSelectedTime: $hasEnd)
                                .padding(24)
                        }
                        if showBreakStartPicker {
                            TimePickerPopup(isPresented: $showBreakStartPicker, selectedTime: $breakStartTime, isSelectedTime: $hasBreakStart)
                                .padding(24)
                        }
                        if showBreakEndPicker {
                            TimePickerPopup(isPresented: $showBreakEndPicker, selectedTime: $breakEndTime, isSelectedTime: $hasBreakEnd)
                                .padding(24)
                        }
                    }
                }
            }
        )
        .task{
            await loadAttendanceConfig()
        }
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
    }
    
    private func loadAttendanceConfig() async {
        await attendanceConfigViewModel.getAttendanceConfig()
        
        guard let config = attendanceConfigViewModel.attendanceConfigPayload else { return }
        
        // set check-in time
        if let checkIn = config.checkInTime.toTimeDate() {
            startTime = checkIn
            hasStart = true
        }
        
        // set check-out time
        if let checkOut = config.checkOutTime.toTimeDate() {
            endTime = checkOut
            hasEnd = true
        }
        
        // break toggle
        isBreakEnabled = config.isBreakTimeEnable
        
        // set break start time
        if let breakStart = config.breakTimeStart.toTimeDate() {
            breakStartTime = breakStart
            hasBreakStart = true
        }
        
        // set break end time
        if let breakEnd = config.breakTimeEnd.toTimeDate() {
            breakEndTime = breakEnd
            hasBreakEnd = true
        }
    }
    
    private func saveTimeSettings() {
        let request = AttendanceConfigRequest(
            checkInTime: startTime.toRequestTimeString(),
            checkOutTime: endTime.toRequestTimeString(),
            isBreakTimeEnable: isBreakEnabled,
            breakTimeStart: breakStartTime.toRequestTimeString(),
            breakTimeEnd: breakEndTime.toRequestTimeString()
        )
        
        Task {
            await attendanceConfigViewModel.createAttendanceConfig(requestBody: request,isStaff: "true")
            
            if attendanceConfigViewModel.isCreateSuccess?.status == "OK" {
                isSuccess = true
                alertTitle = "set time setting successfully"
                alertMessage = "set time setting have been set successfully."
                showAlert = true
            } else {
                isSuccess = false
                alertTitle = "warning set time setting"
                alertMessage = attendanceConfigViewModel.errorMessage ?? "Something went wrong."
                showAlert = true
            }
        }
    }
}
#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}
