import SwiftUI

struct WarningChannelsSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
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
                    Rectangle()
                        .fill(Color.yellow.opacity(0.2)).frame(width: 45, height: 45)
                        .cornerRadius(13)
                    Image("notificationYellow").resizable().scaledToFit().frame(width: 27, height: 27)
                }
                Text(languageManager.localizedString(forKey: "Set Warning Notification Channels"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .foregroundColor(Color.blac)
            }
            .padding(.bottom, 5)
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
    private func channelRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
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


