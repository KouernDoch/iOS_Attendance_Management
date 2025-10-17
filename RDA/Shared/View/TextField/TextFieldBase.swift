import SwiftUI
struct TextFieldBase: View {
    @StateObject var languageManager = LanguageManager()
    @Binding var value: String
    public var label: String
    var body: some View{
        TextField(label, text: $value)
            .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
            .padding()
            .background(Color.background)
            .cornerRadius(10)
    }
}
