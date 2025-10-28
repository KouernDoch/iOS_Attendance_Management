import SwiftUI

struct ForgotPassword: View {
    @StateObject var forgotPasswordViewModel = ForgotPasswordViewModel()
    @EnvironmentObject var languageManager: LanguageManager
    @State var email: String = ""
    @State var isVerifiyEmail: Bool = false
    var body: some View {
        ScrollView{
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
                                .overlay{
                                    if !forgotPasswordViewModel.isValidEmail && !forgotPasswordViewModel.email.isEmpty {
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.error.opacity(0.3), lineWidth: 1)
                                    } else {
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.clear, lineWidth: 1)
                                    }
                                }
                            if let error = forgotPasswordViewModel.errorMessage{
                                Text("\(error)")
                                    .foregroundStyle(Color.error.opacity(0.8))
                            }
                        }
                    }
                    PrimaryButton(title: forgotPasswordViewModel.isLoading ? "loading" : "reset_password", action: {
                        Task{
                            await forgotPasswordViewModel.forgotPassword()
                        }
                    })
                    .disabled(forgotPasswordViewModel.isLoading || !forgotPasswordViewModel.isValidEmail || forgotPasswordViewModel.email.isEmpty)
                    .opacity(forgotPasswordViewModel.isLoading || !forgotPasswordViewModel.isValidEmail || forgotPasswordViewModel.email.isEmpty ? 0.5 : 1)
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
            .onTapGesture {
                self.hideKeyboard()
            }
        }
    }
}

#Preview{
    ForgotPassword()
        .environmentObject(LanguageManager())
}
