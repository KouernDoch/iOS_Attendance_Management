import SwiftUI

struct ForgotPassword: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State var email: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16){
            VStack(alignment: .leading, spacing: 12){
                Group{
                    Text("forgot_password")
                        .font(.custom(languageManager.getFont(),
                            size: UIFont.preferredFont(forTextStyle:
                            .title2).pointSize))
                    Text("Please_enter_your_email_to_reset_the_password")       .font(.custom(languageManager.getFont(),
                                                                                            size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text("your_email")       .font(.custom(languageManager.getFont(),
                                                                                            size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .opacity(0.4)
                    TextFieldEmail(value: $email)
                }
            }
            PrimaryButton(title: "reset_password", action: {
                
            })
            Spacer()
        }
        .padding(.horizontal)
    }
}

#Preview{
    ForgotPassword()
        .environmentObject(LanguageManager())
}
