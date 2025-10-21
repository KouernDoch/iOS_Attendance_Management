import SwiftUI

struct ChangePassword: View {
    @StateObject private var changePasswordViewModel = ChangePasswordViewModel()
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var password: String = ""
    @State var isUpdatePassword: Bool = false
    @State var confirmPassword: String = ""
    @State var newPassword: String = ""
    @State var isHide: Bool = true
    @State var isHideNew: Bool = true
    @State var isHideConfirm: Bool = true
    var body: some View {
        NavigationStack{
            ZStack {
                Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                if let response = changePasswordViewModel.changePasswordResponse {
                    Text(response.message)
                        .foregroundColor(.green)
                        .padding()
                }
                            
                if let error = changePasswordViewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                }
                VStack(alignment: .leading, spacing: 16){
                    VStack(alignment: .leading, spacing: 12){
                        VStack(alignment: .leading){
                            Text(languageManager.localizedString(forKey:  "old_password"))       .font(.custom(languageManager.getFont(),
                                                                                                               size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .opacity(0.4)
                            PasswordHideWhiteBackground(isHide: $isHide, password: $password, label: languageManager.localizedString(forKey: "old_password"))
                            Text(languageManager.localizedString(forKey:  "new_password"))       .font(.custom(languageManager.getFont(),
                                                                                                           size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .opacity(0.4)
                            PasswordHideWhiteBackground(isHide: $isHideNew, password: $newPassword, label: languageManager.localizedString(forKey: "new_password"))
                            Text(languageManager.localizedString(forKey:  "confirm_password"))       .font(.custom(languageManager.getFont(),
                                                                                                                   size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .opacity(0.4)
                            PasswordHideWhiteBackground(isHide: $isHideConfirm, password: $confirmPassword, label: languageManager.localizedString(forKey: "confirm_password"))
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
                    PrimaryButton(title: changePasswordViewModel.isLoading ? "loading..." : "update_password", action: {
//                        isUpdatePassword = true
                        changePasswordViewModel.ChangePassword(oldPassword: password, newPassword: confirmPassword)
                        
                    })
                    .disabled(newPassword.isEmpty || confirmPassword.isEmpty || newPassword != confirmPassword)
                    .opacity(newPassword.isEmpty || confirmPassword.isEmpty || newPassword != confirmPassword ? 0.5 : 1)
                    Spacer()
                }
                .padding(.horizontal)
                .navigationDestination(isPresented: $isUpdatePassword) {
                    LoginView()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar{
            ToolbarItem(placement: .navigationBarLeading){
                CustomBackButtonView(icon: "arrow.left" ,title: "change_password")
            }
        }
    }
}

#Preview{
    ProfileAdminView()
        .environmentObject(LanguageManager())
}
