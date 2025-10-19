import SwiftUI

struct ForgotPassword: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State var email: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16){
            VStack(alignment: .leading, spacing: 12){
                Group{
                    Text(languageManager.localizedString(forKey:  "forgot_password"))
                        .font(.custom(languageManager.getFont(),
                            size: UIFont.preferredFont(forTextStyle:
                            .title2).pointSize))
                    Text(languageManager.localizedString(forKey:  "Please_enter_your_email_to_reset_the_password"))
                        .font(.custom(languageManager.getFont(),
                                                                                            size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text(languageManager.localizedString(forKey:  "your_email"))       .font(.custom(languageManager.getFont(),
                                                                                            size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .opacity(0.4)
                    TextFieldEmail(value: $email)
                }
            }
            PrimaryButton(title: "reset_password", action: {
                
            })
            .disabled(email.isEmpty)
            .opacity(email.isEmpty ? 0.5 : 1)
            Spacer()
        }
        .padding(.horizontal)
    }
}

#Preview{
    ForgotPassword()
        .environmentObject(LanguageManager())
}
