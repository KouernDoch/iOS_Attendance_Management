import SwiftUI
struct LoginHeader: View {
    @StateObject var languageManager = LanguageManager()
    var body: some View {
        Text(languageManager.localizedString(forKey: "login_here"))
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
            .foregroundStyle(Color.prime)
            .bold()
        
        HStack{
            Text(languageManager.localizedString(forKey: "Welcome_back_you’ve_been_missed!"))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal)

    }
}
