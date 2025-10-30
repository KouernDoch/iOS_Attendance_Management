import SwiftUI

struct NotificationSettingsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State private var lateArrival: Bool = true
    @State private var earlyCheckin: Bool = true
    @State private var checkout: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16){
            HStack(spacing: 12){
                Image("bell")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
                Text(languageManager.localizedString(forKey: "Notification Settings"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
            }
            notificationRow(
                title: languageManager.localizedString(forKey: "Late Arrival"),
                subtitle: languageManager.localizedString(forKey: "Get notified when someone is late"),
                isOn: $lateArrival
            )
            notificationRow(
                title: languageManager.localizedString(forKey: "Early Check-in"),
                subtitle: languageManager.localizedString(forKey: "Require GPS location for check-in"),
                isOn: $earlyCheckin
            )
            notificationRow(
                title: languageManager.localizedString(forKey: "Check-out"),
                subtitle: languageManager.localizedString(forKey: "Get notified when someone is check-out"),
                isOn: $checkout
            )
        }
        .padding(12)
        .background(Color.whi)
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    @ViewBuilder
    private func notificationRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center){
            VStack(alignment: .leading, spacing: 6){
                Text(title)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                Text(subtitle)
                    .foregroundStyle(.gray)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
        }
    }
}


