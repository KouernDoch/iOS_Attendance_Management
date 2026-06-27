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
            scrollableContent
        }
    }

    private var scrollableContent: some View {
        ScrollView {
            ZStack {
                Color(colorScheme == .light ? .background : .clear).ignoresSafeArea()
                formColumn
                    .padding(.horizontal)
            }
        }
        .onChange(of: isNavigateToLogin) { newValue in
            if newValue { dismiss() }
        }
        .onChange(of: viewModel.isChangedPassword) { newValue in
            if newValue { dismiss() }
        }
        .alert(
            languageManager.localizedString(forKey: "error"),
            isPresented: $showErrorSheet
        ) {
            Button(languageManager.localizedString(forKey: "close")) {
                showErrorSheet = false
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? languageManager.localizedString(forKey: "something_went_wrong"))
        }
        .onTapGesture {
            hideKeyboard()
        }
        .background(Color.background)
    }

    private var passwordFieldsCard: some View {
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
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
    }

    private var updatePasswordButton: some View {
        let title = viewModel.isLoading
            ? languageManager.localizedString(forKey: "loading...")
            : languageManager.localizedString(forKey: "update_password")
        return PrimaryButton(title: title) {
            Task {
                await viewModel.changePassword()
                if viewModel.errorMessage != nil {
                    showErrorSheet = true
                }
            }
        }
        .opacity(viewModel.isLoading ? 0.5 : 1)
        .disabled(viewModel.isLoading)
    }

    private var formColumn: some View {
        VStack(alignment: .leading, spacing: 16) {
            passwordFieldsCard
            updatePasswordButton
            Spacer()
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
