import SwiftUI

struct ForgotPassword: View {
    @StateObject var forgotPasswordViewModel = ForgotPasswordViewModel()
    @EnvironmentObject var languageManager: LanguageManager
    @State var email: String = ""
    @State var isVerifiyEmail: Bool = false
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading, spacing: 16){
                VStack(alignment: .leading, spacing: 12){
                    Group{
                        Text(languageManager.localizedString(forKey:  "forgot_password"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle:
                                                .title2).pointSize))
                            .bold()
                        Text(languageManager.localizedString(forKey:  "Please_enter_your_email_to_reset_the_password"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        Text(languageManager.localizedString(forKey:  "your_email"))       .font(.custom(languageManager.getFont(),
                                                                                                         size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .opacity(0.4)
                        TextFieldEmail(value: $forgotPasswordViewModel.email)
                    }
                }
                PrimaryButton(title: forgotPasswordViewModel.isLoading ? "reseting_password" : "reset_password", action: {
                    Task{
                        await forgotPasswordViewModel.forgotPassword()
                    }
                })
                .disabled(forgotPasswordViewModel.isLoading || !forgotPasswordViewModel.isValidEmail)
                .opacity(forgotPasswordViewModel.isLoading || !forgotPasswordViewModel.isValidEmail ? 0.5 : 1)
                .onChange(of: forgotPasswordViewModel.isSentOPT){
                    if forgotPasswordViewModel.isSentOPT {
                        isVerifiyEmail = true
                    }
                }
                Spacer()
            }
            .padding(.horizontal)
            .navigationDestination(isPresented: $isVerifiyEmail) {
                VerifyOTP()
            }
        }
    }
}

#Preview{
    ForgotPassword()
        .environmentObject(LanguageManager())
}
