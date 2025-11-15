import SwiftUI
struct PINCodeHeader: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    var body: some View {
        VStack{
            Image("KeyPinCodeYellow")
                .resizable()
                .frame(width: 70, height: 70)
            VStack(spacing: 10) {
                Text(LanguageManager.shared.localizedString(forKey: "set_pin"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                    .fontWeight(.semibold)
                    .foregroundColor(Color.prime)
                
                Text(languageManager.localizedString(forKey: "please_set_up_a_pin_to_proceed"))
                    .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            }
        }
    }
}
