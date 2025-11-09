import SwiftUI
import Combine
@MainActor
class ChangePasswordViewModel: ObservableObject {
    @Published var changePasswordResponse: ChangePasswordModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isChangedPassword: Bool = false
    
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
        do{
            self.isLoading = true
            self.errorMessage = nil
            isChangedPassword = false
            let response = try await UserService.shared.changePassword(oldPassword: oldPassword, newPassword: newPassword, confirmPassword: confirmPassword)
            isLoading = false
            changePasswordResponse = response
            isLoading = false
            isChangedPassword = true
        }catch{
            errorMessage = error.localizedDescription
            isLoading = false
            isChangedPassword = false
        }
        isLoading = false
    }
}
