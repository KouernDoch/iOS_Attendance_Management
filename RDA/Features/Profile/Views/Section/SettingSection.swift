import SwiftUI
struct SettingSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var isPushNotification: Bool
    @Binding var isShowChangeLanguage: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Section {
            Toggle(isOn: $isPushNotification, label: {
                ListItem(
                    icon: colorScheme == .dark ? "notification_white" : "notification",
                    name: "push_notification",
                    description: "allow_permission_to_get_more_information"
                )
                .environmentObject(LanguageManager.shared)
            })
            .tint(.prime)
            Button {
                isShowChangeLanguage = true
            } label: {
                ListItem(icon: colorScheme == .dark ? "language_light" : "language", name: "languages", description: "choose_your_preferred_language")
                Spacer()
                HStack{
                    Image(getLanguageName(identifier:  languageManager.currentLocale.identifier))
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .opacity(0.5)
                }
            }
            .buttonStyle(PlainButtonStyle())
            .sheet(isPresented: $isShowChangeLanguage) {
                ChanngeLanguageItem()
            }
            NavigationLink{
                ChangePassword()
            } label: {
                ListItem(icon: colorScheme == .dark ? "key_light" : "key", name: "change_password", description: "You_can_change_your_current_password")
            }
            NavigationLink{
                ColorSchemePicker()
            } label: {
                ListItem(icon: colorScheme == .light ? "dark" : "light", name: "appearance", description: "appearance_description")
            }
        } header: {
            Text(languageManager.localizedString(forKey: "settings").capitalized)
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
        }
        .listRowSeparator(.hidden)
        .listRowSpacing(8)
        .textCase(nil)
    }
}

#Preview{
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
