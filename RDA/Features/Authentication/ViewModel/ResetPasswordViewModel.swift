import SwiftUI
import Combine
@MainActor
class ResetPasswordViewModel: ObservableObject {
    @Published var resetPasswordResponse: ResetPasswordModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Fields
    @Published var newPassword: String = ""
    @Published var confirmPassword: String = ""
    
    // Validation
    @Published var isValidNewPassword: Bool = false
    @Published var isValidConfirmPassword: Bool = false
    
    @Published var newPasswordError: String?
    @Published var confirmPasswordError: String?
    
    
    @Published var isResetPasswordSuccess: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    
    init() {
        setupValidation()
    }
    
    private func setupValidation() {
        // Validate new password
        $newPassword
            .dropFirst()
            .debounce(for: .seconds(0.6), scheduler: RunLoop.main)
            .removeDuplicates()
            .map { password -> (Bool, String?) in
                guard !password.isEmpty else {
                    return (true, nil)
                }
                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d).{8,}$"
                let isValid = NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: password)
                return (isValid, isValid ? nil : "Password must have 8+ chars, uppercase, lowercase & number.")
            }
            .sink{ [weak self] (isValid, error) in
                self?.isValidNewPassword = isValid
                self?.newPasswordError = error
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest($confirmPassword, $newPassword)
            .dropFirst()
            .debounce(for: .seconds(0.6), scheduler: RunLoop.main)
            .map { confirm, newPassword -> (Bool, String?) in
                if confirm.isEmpty {
                    return (false, nil)
                }
                if confirm != newPassword {
                    return (false, "Passwords do not match.")
                }
                return (true, nil)
            }
            .sink { [weak self] (isValid, error) in
                self?.isValidConfirmPassword = isValid
                self?.confirmPasswordError = error
            }
            .store(in: &cancellables)
    }
    func resetPassword() async{
        guard isValidNewPassword, isValidConfirmPassword else {
            errorMessage = "All field are require."
            return
        }
        
        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        let mockResponse = ResetPasswordModel(
                message: "Reset password successfully.",
                status: "OK",
                requestedTime: "Tuesday, 21 October 2025 19:25:13"
        )
        // delay
        Just(mockResponse)
            .delay(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink{
                [weak self] response in
                self?.isLoading = false
                self?.resetPasswordResponse = response
                self?.isResetPasswordSuccess = true
            }
            .store(in: &cancellables)
    }
}

