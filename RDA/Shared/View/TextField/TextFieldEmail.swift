import SwiftUI
struct TextFieldEmail: View {
    @StateObject var languageManager = LanguageManager()
    @Binding var value: String
    var body: some View{
        TextField("Email", text: $value)
            .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
            .padding()
            .background(Color.background)
            .cornerRadius(10)
            .autocapitalization(.none)
            .keyboardType(.emailAddress)
    }
}
