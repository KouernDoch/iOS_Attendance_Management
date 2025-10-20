import SwiftUI

struct ResetPassword: View {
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
                    PasswordHide(isHide: $isHide, password: $password, label: languageManager.localizedString(forKey: "confirm_password"))
                    Text(languageManager.localizedString(forKey:  "confirm_password"))       .font(.custom(languageManager.getFont(),
                                                                                                           size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .opacity(0.4)
                    PasswordHide(isHide: $isHideConfirm, password: $confirmPassword, label: languageManager.localizedString(forKey: "confirm_password"))
                }
                PrimaryButton(title: "update_password", action: {
                    isUpdatePassword = true
                })
                .disabled(password.isEmpty || confirmPassword.isEmpty || password != confirmPassword)
                .opacity(password.isEmpty || confirmPassword.isEmpty || password != confirmPassword ? 0.5 : 1)
                Spacer()
            }
            .padding(.horizontal)
            .navigationDestination(isPresented: $isUpdatePassword) {
                LoginView()
            }
        }
    }
}

#Preview{
    ResetPassword()
        .environmentObject(LanguageManager())
}
