import SwiftUI

struct ResetPassword: View {
    // view model
    @StateObject var resetPasswordViewModel: ResetPasswordViewModel = ResetPasswordViewModel()
    
    @EnvironmentObject var languageManager: LanguageManager
    @State var password: String = ""
    @State var isUpdatePassword: Bool = false
    @State var confirmPassword: String = ""
    @State var isHide: Bool = true
    @State var isHideConfirm: Bool = true
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading, spacing: 16){
                VStack(alignment: .leading, spacing: 12){
                    Text(languageManager.localizedString(forKey: "set_new_password"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle:
                                            .title2).pointSize))
                    Text(languageManager.localizedString(forKey:  "create_new_password_instructions"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text(languageManager.localizedString(forKey:  "password"))       .font(.custom(languageManager.getFont(),
                                                                                                   size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .opacity(0.4)
                    PasswordHide(isHide: $isHide, password: $resetPasswordViewModel.newPassword, label: languageManager.localizedString(forKey: "new_password"))
                        .overlay{
                            if !resetPasswordViewModel.isValidNewPassword && !resetPasswordViewModel.newPassword.isEmpty {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.error.opacity(0.3), lineWidth: 1)
                            } else {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.clear, lineWidth: 1)
                            }
                        }
                    if let error = resetPasswordViewModel.errorMessage{
                        Text("\(error)")
                            .foregroundStyle(Color.error.opacity(0.8))
                    }

                    Text(languageManager.localizedString(forKey:  "confirm_password"))       .font(.custom(languageManager.getFont(),
                                                                                                           size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .opacity(0.4)
                    PasswordHide(isHide: $isHideConfirm, password: $resetPasswordViewModel.confirmPassword, label: languageManager.localizedString(forKey: "confirm_password"))
                        .overlay{
                            if !resetPasswordViewModel.isValidConfirmPassword && !resetPasswordViewModel.confirmPassword.isEmpty {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.error.opacity(0.3), lineWidth: 1)
                            } else {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.clear, lineWidth: 1)
                            }
                        }
                    if let error = resetPasswordViewModel.errorMessage{
                        Text("\(error)")
                            .foregroundStyle(Color.error.opacity(0.8))
                    }
                }
                PrimaryButton(title: "update_password", action: {
                    Task{
                        await resetPasswordViewModel.resetPassword()
                    }
                })
                .disabled(resetPasswordViewModel.isLoading)
                .opacity(password.isEmpty || confirmPassword.isEmpty || password != confirmPassword ? 0.5 : 1)
                .onChange(of: resetPasswordViewModel.isResetPasswordSuccess){
                    if resetPasswordViewModel.isValidConfirmPassword{
                        isUpdatePassword = true
                    }
                }
                Spacer()
            }
            .padding(.horizontal)
            .navigationDestination(isPresented: $isUpdatePassword) {
                LoginView()
            }
            .onTapGesture {
                self.hideKeyboard()
            }
        }
    }
}

#Preview{
    ResetPassword()
        .environmentObject(LanguageManager())
}
