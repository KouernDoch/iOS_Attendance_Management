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
    
    @Published var isResetPasswordSuccess: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    
    init() {
        setupValidation()
    }
    
    private func setupValidation() {
        // Validate new password
        $newPassword
            .receive(on: RunLoop.main)
            .map { password in
                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d).{8,}$"
                return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: password)
            }
            .assign(to: \.isValidNewPassword, on: self)
            .store(in: &cancellables)
        
        // Validate confirm password
        Publishers.CombineLatest($newPassword, $confirmPassword)
            .receive(on: RunLoop.main)
            .map { newPassword, confirmPassword in
                !confirmPassword.isEmpty && newPassword == confirmPassword
            }
            .assign(to: \.isValidConfirmPassword, on: self)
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
        
        let mockResponse: ResetPasswordModel
        if confirmPassword == newPassword {
            mockResponse = ResetPasswordModel(
                message: "Reset password successfully.",
                status: "OK",
                requestedTime: "Tuesday, 21 October 2025 19:25:13"
            )
        } else {
            mockResponse = ResetPasswordModel(
                message: "Can't update password.",
                status: "404",
                requestedTime: "Tuesday, 21 October 2025 19:25:13"
            )
        }
        
        // delay
        Just(mockResponse)
            .delay(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink{
                [weak self] response in
                self?.isLoading = false
                self?.resetPasswordResponse = response
                if let message = self?.resetPasswordResponse?.message{
                    self?.errorMessage = response.message
                    if message == "OK"{
                        self?.isResetPasswordSuccess = true
                    }
                }
            }
            .store(in: &cancellables)
    }
}

