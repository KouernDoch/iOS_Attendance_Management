import Foundation
import SwiftUI
import Combine
@MainActor
final class AuthTestModeViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""    
    @Published var deviceID = ""
    @Published var FCMToken = ""
    
    @Published var errorMessage: String?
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
                guard !password.isEmpty else{
                    return true
                }
                let regex = ".*"
                return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: password)
            }
            .sink{ [weak self] isValidPassword in
                guard let self = self else { return }
                if !self.password.isEmpty{
                    self.isValidPassword = isValidPassword
                    self.passwordError = "Please enter a strong password!"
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
            var deviceID: String{
                if email == "pozzliik1280@gmail.com"{
                    return "f9e8d7c6-v7a4-3210-fedc-ba9876543210"
                }else if email == "moeurnsovanara181004@gmail.com"{
                    return "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
                } else if email == "liip28369@gmail.com" {
                    return "g1b2c3d4-e5f6-6890-afcd-ef1234567877"
                }
                return "XXXXXXXX-XXXXXXXXXXXXXX"
            }
            
            var FCMToken: String{
                if email == "nhanhkimson.biu@gmail.com"{
                    return "dGVzdF9mY21fdG9rZW5fc3RhZmZfYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnc3eHl6MTIzNDU2Nzg5MGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3"
                }else if email == "moeurnsovanara181004@gmail.com"{
                    return "dGVzdF9mY21fdG9rZW5fc3R1ZGVudF8xMjM0NTY3ODkwYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnc3eHl6MTIzNDU2Nzg5MGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3"
                } else if email == "liip28369@gmail.com" {
                    return "dGVzdF9mY21fdG9rZW5fi3R1ZGVudF8xMjM0NTY3ODkwYKJjZGVmZ2hpamtsbW5vcHDyc3R1knc3eHl6MTIzNDU2Nzg5MGFiY2RlZmdoaWprbG1ub3BxgvN0dXZ3"
                }
                return "XXXXXXXX-XXXXXXXXXXXXXX"
            }

            
            let user = try await UserService.shared.loginWithTestMode(email: email, password: password, deviceID: deviceID, fcmToken: FCMToken)
//            print("user: \(user.message)")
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
                Authentication.shared.clearCredentials()
                UserService.shared.refreshFCMToken()
                isLoading = false
                isAuthenticated = false
                currentUser = nil
                email = ""
                password = ""
                errorMessage = nil
                print("Logged out successfully")
                print(" Logout successful")
            }
        } catch {
            errorMessage = error.localizedDescription
            print(" Logout error:", errorMessage ?? "")
            isLoading = false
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
