import SwiftUI

struct ChangePassword: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var password: String = ""
    @State var isUpdatePassword: Bool = false
    @State var confirmPassword: String = ""
    @State var isHide: Bool = true
    @State var isHideConfirm: Bool = true
    var body: some View {
        NavigationStack{
            ZStack {
                Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                
                VStack(alignment: .leading, spacing: 16){
                    VStack(alignment: .leading, spacing: 12){
                        Text(languageManager.localizedString(forKey: "set_new_password"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle:
                                                .title2).pointSize))
                        Text(languageManager.localizedString(forKey:  "create_new_password_instructions"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        VStack(alignment: .leading){
                            Text(languageManager.localizedString(forKey:  "old_password"))       .font(.custom(languageManager.getFont(),
                                                                                                               size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .opacity(0.4)
                            PasswordHide(isHide: $isHide, password: $password, label: languageManager.localizedString(forKey: "old_password"))
                            Text(languageManager.localizedString(forKey:  "password"))       .font(.custom(languageManager.getFont(),
                                                                                                           size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .opacity(0.4)
                            PasswordHide(isHide: $isHide, password: $password, label: languageManager.localizedString(forKey: "confirm_password"))
                            Text(languageManager.localizedString(forKey:  "confirm_password"))       .font(.custom(languageManager.getFont(),
                                                                                                                   size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .opacity(0.4)
                            PasswordHide(isHide: $isHideConfirm, password: $confirmPassword, color: .white , label: languageManager.localizedString(forKey: "confirm_password"))
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.whi)
                                .fill(colorScheme == .dark ? .black : .white)
                                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )

                        .cornerRadius(12)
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
}

#Preview{
    ChangePassword()
        .environmentObject(LanguageManager())
}
