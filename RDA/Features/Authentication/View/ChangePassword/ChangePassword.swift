import SwiftUI

struct ChangePassword: View {
    @StateObject private var viewModel = ChangePasswordViewModel()
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var isHideOld = true
    @State private var isHideNew = true
    @State private var isHideConfirm = true
    @State private var isNavigateToLogin = false
    
    @State private var showErrorSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView{
                ZStack {
                    Color(colorScheme == .light ? .background : .clear).ignoresSafeArea()
                    
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            // OLD PASSWORD
                            Text(languageManager.localizedString(forKey: "old_password"))
                                .font(.custom(languageManager.getFont(),
                                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            
                            PasswordHideWhiteBackground(
                                isHide: $isHideOld,
                                password: $viewModel.oldPassword,
                                label: languageManager.localizedString(forKey: "old_password")
                            )
                            
                            if !viewModel.isValidOldPassword && !viewModel.oldPassword.isEmpty {
                                Text("Invalid old password")
                                    .foregroundColor(.red)
                                    .font(.caption)
                            }
                            
                            // NEW PASSWORD
                            Text(languageManager.localizedString(forKey: "new_password"))
                                .font(.custom(languageManager.getFont(),
                                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            
                            PasswordHideWhiteBackground(
                                isHide: $isHideNew,
                                password: $viewModel.newPassword,
                                label: languageManager.localizedString(forKey: "new_password")
                            )
                            
                            if !viewModel.isValidNewPassword && !viewModel.newPassword.isEmpty {
                                Text("Password must include uppercase, lowercase, number (min 8 chars)")
                                    .foregroundColor(.red)
                                    .font(.caption)
                            }
                            
                            // CONFIRM PASSWORD
                            Text(languageManager.localizedString(forKey: "confirm_password"))
                                .font(.custom(languageManager.getFont(),
                                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            
                            PasswordHideWhiteBackground(
                                isHide: $isHideConfirm,
                                password: $viewModel.confirmPassword,
                                label: languageManager.localizedString(forKey: "confirm_password")
                            )
                            
                            if !viewModel.isValidConfirmPassword && !viewModel.confirmPassword.isEmpty {
                                Text("Passwords do not match")
                                    .foregroundColor(.red)
                                    .font(.caption)
                            }
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(colorScheme == .dark ? .black : .white)
                                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        
                        // BUTTON
                        PrimaryButton(
                            title: viewModel.isLoading
                            ? languageManager.localizedString(forKey: "loading...")
                            : languageManager.localizedString(forKey: "update_password"),
                            action: {
                                Task{
                                    await viewModel.changePassword()
                                    if viewModel.errorMessage != nil {
                                        showErrorSheet = true
                                    }
                                }
                            }
                        )
                        .opacity(!viewModel.isLoading ? 1 : 0.5)
                        .disabled(viewModel.isLoading)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .navigationDestination(isPresented: $isNavigateToLogin) {
                        ProfileAdminView()
                    }
                }
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        CustomBackButtonView(icon: "arrow.left")
                    }
                }
            }
            .alert(isPresented: $showErrorSheet) {
                Alert(
                    title: Text(languageManager.localizedString(forKey: "error")),
                    message: Text(viewModel.errorMessage ?? languageManager.localizedString(forKey: "something_went_wrong"))
                        .foregroundStyle(Color.red),
                    dismissButton: .default(Text(languageManager.localizedString(forKey: "close"))) {
                        showErrorSheet = false
                        viewModel.errorMessage = nil
                    }
                )
            }
            .onTapGesture {
                self.hideKeyboard()
            }
        }
    }
}

#Preview {
    ChangePassword()
        .environmentObject(LanguageManager())
}
