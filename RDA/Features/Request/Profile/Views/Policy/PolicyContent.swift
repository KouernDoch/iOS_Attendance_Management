import SwiftUI
struct PolicyContent: View {
    @EnvironmentObject var languageManager: LanguageManager
    var icon: String?
    var content: String?
    var body: some View {
        HStack{
            Image(icon ?? "")
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
            Text(languageManager.localizedString(forKey:  content ?? ""))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
            Spacer()
        }
        .multilineTextAlignment(.leading)
        
    }
}
