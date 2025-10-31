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

    var body: some View {
        DropDownMenu(
            isExpanded: Binding(get: { expandedSection == "warn" }, set: { expandedSection = $0 ? "warn" : nil }),
            hint: "Warning & Alert Settings",
            icon: "setRuleWarning",
            policyInfo: "You can set warning & alert settings",
            size: 27,
            content: {
                VStack(alignment: .leading, spacing: 12){
                    Text(languageManager.localizedString(forKey: "Student Warning Thresholds"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text(languageManager.localizedString(forKey: "Automatically escalate warnings based on frequency"))
                        .foregroundStyle(.secondary)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle:.footnote).pointSize))
                    VStack {
                        WarningRow(title: languageManager.localizedString(forKey: "Late"), leftValue: $lateWarning, rightValue: $lateAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "Take a leave"), leftValue: $leaveWarning, rightValue: $leaveAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "Absent without info"), leftValue: $absentWarning, rightValue: $absentAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "Go outside"), leftValue: $outsideWarning, rightValue: $outsideAlert)
                        WarningRow(title: languageManager.localizedString(forKey: "Leave early"), leftValue: $earlyWarning, rightValue: $earlyAlert)
                    }
                    .padding()
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    }
                }
            }
        )
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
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
            .padding(.horizontal, 12)
            .frame(width: 95, height: 55)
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
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .focused($focused)
            .padding(.vertical,5)
            .padding(.horizontal, 12)
            .frame(width: 95, height: 55)
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1))
            }
            .onChange(of: text) { oldValue, newValue in
                let filtered = newValue.filter { $0.isNumber }
                if filtered != newValue { text = filtered }
                if text.isEmpty { text = "0" }
            }
    }
}

#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}


