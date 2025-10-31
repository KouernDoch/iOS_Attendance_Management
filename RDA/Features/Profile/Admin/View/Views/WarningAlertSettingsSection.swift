import SwiftUI

struct WarningAlertSettingsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var expandedSection: String?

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
            icon: "time",
            policyInfo: "You can set warning & alert settings",
            content: {
                VStack(alignment: .leading, spacing: 12){
                    Text(languageManager.localizedString(forKey: "Student Warning Thresholds"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text(languageManager.localizedString(forKey: "Automatically escalate warnings based on frequency"))
                        .foregroundStyle(.secondary)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                    WarningGridHeader()
                    WarningRow(title: languageManager.localizedString(forKey: "Late"), leftValue: $lateWarning, rightValue: $lateAlert)
                    WarningRow(title: languageManager.localizedString(forKey: "Take a leave"), leftValue: $leaveWarning, rightValue: $leaveAlert)
                    WarningRow(title: languageManager.localizedString(forKey: "Absent without information"), leftValue: $absentWarning, rightValue: $absentAlert)
                    WarningRow(title: languageManager.localizedString(forKey: "Go outside"), leftValue: $outsideWarning, rightValue: $outsideAlert)
                    WarningRow(title: languageManager.localizedString(forKey: "Leave early"), leftValue: $earlyWarning, rightValue: $earlyAlert)
                }
            }
        )
    }
}

struct WarningGridHeader: View {
    var body: some View {
        HStack(spacing: 16){
            RoundedLabel(text: "")
                .opacity(0)
            RoundedLabel(text: "0")
                .opacity(0)
            RoundedLabel(text: "0")
                .opacity(0)
        }
        .overlay(alignment: .leading) {
            Color.clear.frame(height: 44)
        }
    }
}

struct WarningRow: View {
    let title: String
    @Binding var leftValue: String
    @Binding var rightValue: String
    var body: some View {
        HStack(spacing: 16){
            RoundedLabel(text: title)
            NumberField(text: $leftValue)
            NumberField(text: $rightValue)
        }
    }
}

struct RoundedLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct NumberField: View {
    @Binding var text: String
    @FocusState private var focused: Bool
    var body: some View {
        TextField("0", text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .focused($focused)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .onChange(of: text) { oldValue, newValue in
                let filtered = newValue.filter { $0.isNumber }
                if filtered != newValue { text = filtered }
                if text.isEmpty { text = "0" }
            }
    }
}


