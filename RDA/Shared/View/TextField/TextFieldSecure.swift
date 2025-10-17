import SwiftUI
struct TextFieldSecure: View {
    @StateObject var languageManager = LanguageManager()
    @Binding var value: String
    var body: some View{
        SecureField("Password", text: $value)
            .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
            .padding()
            .background(Color.background)
            .cornerRadius(10)
    }
}
