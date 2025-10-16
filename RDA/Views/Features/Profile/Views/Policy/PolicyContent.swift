import SwiftUI
struct PolicyContent: View {
    @EnvironmentObject var languageManager: LanguageManager
    var icon: String?
    var content: String?
    var body: some View {
        HStack{
            Image(systemName: icon ?? "exclamationmark.triangle")
                .foregroundStyle(Color.error)
            Text(languageManager.localizedString(forKey:  content ?? ""))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
            Spacer()
        }
        .multilineTextAlignment(.leading)
        
    }
}
