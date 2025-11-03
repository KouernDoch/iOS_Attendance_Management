import SwiftUI
import Combine
@MainActor
class ChangePasswordViewModel: ObservableObject {
    @Published var changePasswordResponse: ChangePasswordModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Fields
    @Published var oldPassword: String = ""
    @Published var newPassword: String = ""
    @Published var confirmPassword: String = ""
    
    // Validation
    @Published var isValidOldPassword: Bool = false
    @Published var isValidNewPassword: Bool = false
    @Published var isValidConfirmPassword: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    
    init() {
        setupValidation()
    }
    
    private func setupValidation() {
        // Validate old password
        $oldPassword
            .debounce(for: 1, scheduler: RunLoop.main)
            .map{ oldPassword in
                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d)\\S{8,}$"
                return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: oldPassword)
            }
            .assign(to: \.isValidOldPassword, on: self)
            .store(in: &cancellables)
        
        // Validate new password
        $newPassword
            .receive(on: RunLoop.main)
            .map { password in
                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d)\\S{8,}$"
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
    func changePassword() async{
        guard isValidOldPassword, isValidNewPassword, isValidConfirmPassword else {
            errorMessage = "All field are require."
            return
        }
        
        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        let mockResponse = ChangePasswordModel(
            message: "Change password successfully.",
            status: "OK",
            requestedTime: "Tuesday, 21 October 2025 19:25:13"
        )
        // delay
        Just(mockResponse)
            .delay(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink{
                [weak self] response in
                self?.isLoading = false
                self?.changePasswordResponse = response
            }
            .store(in: &cancellables)
    }
}
