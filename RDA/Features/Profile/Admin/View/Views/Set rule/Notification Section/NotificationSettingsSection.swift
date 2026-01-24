import SwiftUI

struct NotificationSettingsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @State private var expandedSection: String? = nil
    
    @State private var expandedSectionStaff: String? = nil
    
    @State private var lateArrival: Bool = true
    @State private var earlyCheckin: Bool = true
    @State private var checkout: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16){
            HStack(spacing: 12){
                Image("setRuleWarning")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 27, height: 27)
                Text(languageManager.localizedString(forKey: "rule_settings"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
            }
//            notificationRow(
//                title: languageManager.localizedString(forKey: "Late Arrival"),
//                subtitle: languageManager.localizedString(forKey: "Get notified when someone is late"),
//                isOn: $lateArrival
//            )
//            notificationRow(
//                title: languageManager.localizedString(forKey: "Early Check-in"),
//                subtitle: languageManager.localizedString(forKey: "Require GPS location for check-in"),
//                isOn: $earlyCheckin
//            )
//            notificationRow(
//                title: languageManager.localizedString(forKey: "Check-out"),
//                subtitle: languageManager.localizedString(forKey: "Get notified when someone is check-out"),
//                isOn: $checkout
//            )
            TimeSettingsSection(expandedSection: $expandedSection)
            TimeSettingsSectionStaff(expandedSectionStaff: $expandedSectionStaff)
            WarningAlertSettingsSection(expandedSection: $expandedSection)
            CardLinkRow()
        }
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1) ,radius: 0.5, x: 0, y: 0.5)
    }
    
    @ViewBuilder
    private func notificationRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center){
            VStack(alignment: .leading, spacing: 6){
                Text(title)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                Text(subtitle)
                    .foregroundStyle(.gray)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            }
            Spacer()
            Toggle("", isOn: isOn)
                .scaleEffect(0.8)
                .labelsHidden()
                .tint(Color.prime)
            }
    }
}

#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}


