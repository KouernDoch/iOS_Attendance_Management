import SwiftUI

struct ChangePassword: View {
    @StateObject private var viewModel = ChangePasswordViewModel()
    @EnvironmentObject private var profileViewModel: ProfileAdminViewModel
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss

    @State private var isHideOld = true
    @State private var isHideNew = true
    @State private var isHideConfirm = true
    @State private var isNavigateToLogin = false
    @State private var showErrorSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack {
                    Color(colorScheme == .light ? .background : .clear).ignoresSafeArea()
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            PasswordSectionView(
                                titleKey: "old_password",
                                password: $viewModel.oldPassword,
                                isHide: $isHideOld,
                                isValid: viewModel.isValidOldPassword,
                                errorMessage: "Invalid old password",
                                colorScheme: colorScheme
                            )

                            PasswordSectionView(
                                titleKey: "new_password",
                                password: $viewModel.newPassword,
                                isHide: $isHideNew,
                                isValid: viewModel.isValidNewPassword,
                                errorMessage: "Password must include uppercase, lowercase, number (min 8 chars)",
                                colorScheme: colorScheme
                            )

                            PasswordSectionView(
                                titleKey: "confirm_password",
                                password: $viewModel.confirmPassword,
                                isHide: $isHideConfirm,
                                isValid: viewModel.isValidConfirmPassword,
                                errorMessage: "Passwords do not match",
                                colorScheme: colorScheme
                            )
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

                        PrimaryButton(
                            title: viewModel.isLoading
                            ? languageManager.localizedString(forKey: "loading...")
                            : languageManager.localizedString(forKey: "update_password")
                        ) {
                            Task {
                                await viewModel.changePassword()
                                if viewModel.errorMessage != nil {
                                    showErrorSheet = true
                                }
                            }
                        }
                        .opacity(viewModel.isLoading ? 0.5 : 1)
                        .disabled(viewModel.isLoading)

                        Spacer()
                    }
                    .padding(.horizontal)
                }
            }
//            .navigationDestination(isPresented: $isNavigateToLogin) {
//                ProfileAdminView()
//                    .environmentObject(profileViewModel)
//            }
            .onChange(of: isNavigateToLogin){ oldValue, newValue in
                dismiss()
            }
            .onChange(of: viewModel.isChangedPassword){ oldValue, newValue in
                dismiss()
            }
            
//            .navigationBarBackButtonHidden(true)
//            .navigationDestination(isPresented: $viewModel.isChangedPassword) {
//                ProfileAdminView()
//                    .environmentObject(profileViewModel)
//            }
//            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    CustomBackButtonView(icon: "arrow.left")
                }
            }
            .alert(isPresented: $showErrorSheet) {
                Alert(
                    title: Text(languageManager.localizedString(forKey: "error")),
                    message: Text(viewModel.errorMessage ?? languageManager.localizedString(forKey: "something_went_wrong")),
                    dismissButton: .default(Text(languageManager.localizedString(forKey: "close"))) {
                        showErrorSheet = false
                        viewModel.errorMessage = nil
                    }
                )
            }
            .onTapGesture {
                hideKeyboard()
            }
            .background(Color.background)
        }
    }
}

#Preview {
    ChangePassword()
        .environmentObject(LanguageManager())
}

struct PasswordSectionView: View {
    @EnvironmentObject var languageManager: LanguageManager
    var titleKey: String
    @Binding var password: String
    @Binding var isHide: Bool
    var isValid: Bool
    var errorMessage: String?
    var colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(languageManager.localizedString(forKey: titleKey))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))

            PasswordHideWhiteBackground(
                isHide: $isHide,
                password: $password,
                label: languageManager.localizedString(forKey: titleKey)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        !isValid && !password.isEmpty ? Color.error.opacity(0.3) : Color.clear,
                        lineWidth: 1
                    )
            )
            if !isValid && !password.isEmpty, let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
        .padding(.vertical, 4)
    }
}
