import Foundation
import SwiftUI
import Combine
@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    
    @Published var errorMessage: String?
    @Published var logoutErrorMessage: String?
    @Published var isAuthenticated = false
    @Published var currentUser: AuthModel?
    @Published var isLoading = false
    
    
    @Published var isValidEmail = false
    @Published var isValidPassword = false
    
    @Published var emailError: String?
    @Published var passwordError: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    private let userInfoKey = "userInfo"
    private var cacellables = Set<AnyCancellable>()
    
    
    @StateObject var pinCodeViewModel = PinCodeViewModel()
    init() {
        setupValidation()
    }
    
    func setupValidation(){
        $email
            .dropFirst()
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .removeDuplicates()
            .map { email -> Bool in
                guard !email.isEmpty else{
                    return true
                }
                let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
                return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
            }
            .sink{ [weak self] isValidEmail in
                guard let self = self else { return }
                if !self.email.isEmpty{
                    self.isValidEmail = isValidEmail
                    self.emailError = "Pleace enter a valid email addreess!"
                }else {
                    self.emailError = nil
                }
            }
            .store(in: &cancellables)
        
        $password
            .receive(on: RunLoop.main)
            .removeDuplicates()
            .map { password -> Bool in
// remove validation string password when login
//                guard !password.isEmpty else{
//                    return true
//                }
//                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d).{8,}$"
//                return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: password)
                return !password.isEmpty
            }
            .sink{ [weak self] isValidPassword in
                guard let self = self else { return }
                if !self.password.isEmpty{
                    self.isValidPassword = isValidPassword
//                    self.passwordError = "Please enter a strong password!"
                    self.passwordError = nil // remove strong password validation
                }else{
                    self.passwordError = nil
                }
            }
            .store(in: &cancellables)
    }
    
    var isFormValid: Bool {
        return isValidEmail && isValidPassword
    }
    
    func login() async {
        guard isFormValid else {
            errorMessage = "Please enter both email and password"
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let user = try await UserService.shared.login(email: email, password: password)
            self.currentUser = user
            self.isAuthenticated = true
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
            self.isAuthenticated = false
        }
        isLoading = false
    }
    
    func logout() async {
        do {
            isLoading = true
            let response = try await UserService.shared.logout()
            if response?.status == "OK"{
//                UserService.shared.refreshFCMToken()
                Authentication.shared.clearCredentials()
                isLoading = false
                isAuthenticated = false
                currentUser = nil
                email = ""
                password = ""
                errorMessage = nil
                print("Logged out successfully")
                print(" Logout successful")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5){
                    UserService.shared.refreshFCMToken()
                }
            }
        } catch {
            logoutErrorMessage = error.localizedDescription
            print(" Logout error:", errorMessage ?? "")
            NativeAlertManager.shared.showError(title: "can't_logout", message: error.localizedDescription)
            isLoading = false
            if (error as NSError).code == 401 {
                print("Refresh token expired, logging out...")
                DispatchQueue.main.async {
                    Authentication.shared.logout()
                }
            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
//                Authentication.shared.clearCredentials()
//                UserService.shared.refreshFCMToken()
//            }
        }
        isLoading = false
    }
        
    func getUserRole() -> UserRoles {
        let role = Authentication.shared.getRole()
        switch role {
        case "admin": return .admin
        case "staff": return .staff
        case "student": return .student
        default: return .student
        }
    }
}
