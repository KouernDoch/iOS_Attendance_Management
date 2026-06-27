import SwiftUI

struct WarningAlertSettingsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var expandedSection: String?
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    @State private var lateWarning: String = "0"
    @State private var lateAlert: String = "0"
    @State private var leaveWarning: String = "0"
    @State private var leaveAlert: String = "0"
    @State private var absentWarning: String = "0"
    @State private var absentAlert: String = "0"
    @State private var outsideWarning: String = "0"
    @State private var outsideAlert: String = "0"
    @State private var earlyWarning: String = "0"
    @State private var earlyAlert: String = "0"
    
    // alert
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    @ObservedObject private var warningAlertSettingViewModel = WarningAlertSettingViewModel()
    
    var body: some View {
        DropDownMenu(
            isExpanded: Binding(get: { expandedSection == "warn" }, set: { expandedSection = $0 ? "warn" : nil }),
            hint: languageManager.localizedString(forKey: "warning_alert_settings"),
            icon: "setRuleWarning",
            policyInfo: languageManager.localizedString(forKey: "you_can_set_warning_alert_settings"),
            size: 27,
            content: {
                VStack(alignment: .leading, spacing: 12){
                    Text(languageManager.localizedString(forKey: "student_warning_thresholds"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text(languageManager.localizedString(forKey: "auto_escalate_warnings_based_on_frequency"))
                        .foregroundStyle(.secondary)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle:.footnote).pointSize))
                    VStack {
                        WarningRow(title: languageManager.localizedString(forKey: "late"), leftValue: $lateWarning, rightValue: $lateAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "take_a_leave"), leftValue: $leaveWarning, rightValue: $leaveAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "absent_without_info"), leftValue: $absentWarning, rightValue: $absentAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "go_outside"), leftValue: $outsideWarning, rightValue: $outsideAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "leave_early"), leftValue: $earlyWarning, rightValue: $earlyAlert)
                        HStack{
                            Spacer()
                            PrimaryButton(title: "save",isInfinity: false, action: {
                                saveWarningAlertSetting()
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
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    }
                }
            }
        )
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
        .task {
            await loadWarningAlertSetting()
        }
    }
    
    private func loadWarningAlertSetting() async {
        await warningAlertSettingViewModel.fetchWarningAlertSetting()
        
        guard let config = warningAlertSettingViewModel.warningAlertSettingPayload else { return }
        
        // Convert  Double → String
        lateWarning = String(config.late)
        lateAlert = String(config.maxLate)
        
        leaveWarning = String(config.leave)
        leaveAlert = String(config.maxLeave)
        
        absentWarning = String(config.absent)
        absentAlert = String(config.maxAbsent)
        
        outsideWarning = String(config.gotOutSide)
        outsideAlert = String(config.maxGotOut)
        
        earlyWarning = String(config.leaveEarly)
        earlyAlert = String(config.maxLeaveEarly)
    }
    
    private func saveWarningAlertSetting() {
        let request = WarningAlertSettingRequest(
            totalScore: 5,
            late: Double(lateWarning) ?? 0.0,
            leave: Double(leaveWarning) ?? 0.0,
            gotOutSide: Double(outsideWarning) ?? 0.0,
            leaveEarly: Double(earlyWarning) ?? 0.0,
            absent: Double(absentWarning) ?? 0.0,
            maxLate: Int(lateAlert) ?? 0,
            maxLeave: Int(leaveAlert) ?? 0,
            maxAbsent: Int(absentAlert) ?? 0,
            maxGotOut: Int(outsideAlert) ?? 0,
            maxLeaveEarly: Int(earlyAlert) ?? 0
        )
        Task{
            await warningAlertSettingViewModel.createWarningAlertSetting(requestBody: request)
            if warningAlertSettingViewModel.isCreateSuccess?.status == "OK"{
                isSuccess  = true
                alertTitle = "set warning alert setting successfully"
                alertMessage = "set warning alert setting have been set succesfully."
                showAlert = true
            }else {
                isSuccess = false
                alertTitle = "warning set warning alert setting"
                alertMessage = warningAlertSettingViewModel.isCreateSuccess?.message ?? "Something went wrong."
                showAlert = true
            }
        }
    }
}

struct WarningRow: View {
    let title: String
    @Binding var leftValue: String
    @Binding var rightValue: String
    var body: some View {
        HStack {
            RoundedLabel(text: title)
            NumberField(text: $leftValue)
            NumberField(text: $rightValue)
        }
    }
}

struct RoundedLabel: View {
    @EnvironmentObject var languageManager: LanguageManager
    let text: String
    var body: some View {
        Text(text)
            .padding(.vertical,5)
            .padding(.horizontal, 10)
            .frame(width: 93, height: 55)
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1))
            }
    }
}

struct NumberField: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var text: String
    @FocusState private var focused: Bool
    
    var body: some View {
        TextField("0", text: $text)
            .keyboardType(.default)
            .autocorrectionDisabled(true)
            .textInputAutocapitalization(.never)
            .multilineTextAlignment(.center)
            .focused($focused)
            .padding(.vertical,5)
            .padding(.horizontal, 10)
            .frame(width: 93, height: 55)
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1))
            }
            .onChange(of: text) { newValue in
                // Allow only numbers and a single dot for decimal input.
                let allowed = newValue.filter { $0.isNumber || $0 == "." }
                var filtered = ""
                var hasDot = false
                
                for char in allowed {
                    if char == "." {
                        if hasDot { continue }
                        hasDot = true
                    }
                    filtered.append(char)
                }
                
                if filtered != newValue {
                    text = filtered
                }
            }
            .onChange(of: focused) {isFocused in
                if !isFocused {
                    // If user ends with ".", convert "0." → "0"
                    if text.last == "." { text.removeLast() }
                    if text.isEmpty { text = "0" }
                }
            }
    }
}



#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}


