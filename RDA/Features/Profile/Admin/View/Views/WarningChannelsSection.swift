import SwiftUI

struct WarningChannelsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State private var isExpanded: Bool = true
    @State private var emailOn: Bool = true
    @State private var pushOn: Bool = true
    
    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 16){
                channelRow(
                    title: languageManager.localizedString(forKey: "Email Notifications"),
                    subtitle: languageManager.localizedString(forKey: "Send warning emails to users"),
                    isOn: $emailOn
                )
                channelRow(
                    title: languageManager.localizedString(forKey: "App Push Notifications"),
                    subtitle: languageManager.localizedString(forKey: "Send push notifications through the app"),
                    isOn: $pushOn
                )
            }
        } label: {
            HStack(spacing: 12){
                ZStack{
                    Circle().fill(Color.yellow.opacity(0.2)).frame(width: 36, height: 36)
                    Image("bell").resizable().scaledToFit().frame(width: 20, height: 20)
                }
                Text(languageManager.localizedString(forKey: "Set Warning Notification Channels"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
            }
        }
        .disclosureGroupStyle(CustomDisclosureGroupStyle())
        .padding(12)
        .background(Color.whi)
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    @ViewBuilder
    private func channelRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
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


