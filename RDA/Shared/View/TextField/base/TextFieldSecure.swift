import SwiftUI
struct TextFieldSecure: View {
    @StateObject var languageManager = LanguageManager()
    @Environment(\.colorScheme) var colorScheme
    @Binding var value: String
    var label: String?
    var body: some View{
        SecureField(languageManager.localizedString(forKey: label ?? "password"), text: $value)
            .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(colorScheme == .dark ? Color.gra.opacity(0.5) : Color.background)
            .cornerRadius(10)
    }
}
#Preview{
    ChangePassword()
        .environmentObject(LanguageManager())
}

