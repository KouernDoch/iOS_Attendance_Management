import Foundation
import SwiftUI
import Combine
@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    
    
    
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
        loadPersistedUser()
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
//                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d).{8,}$"
                let regex = "^[A-Za-z0-9]{3,}$"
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
            let user = try await UserService.shared.login(email: email, password: password, deviceID: "a1b2c3d4-e5f6-7890-abcd-ef1234567890", fcmToken: "dGVzdF9mY21fdG9rZW5fc3R1ZGVudF8xMjM0NTY3ODkwYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnc3eHl6MTIzNDU2Nzg5MGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3")
            self.currentUser = user
            self.isAuthenticated = true
            self.errorMessage = nil
        } catch {
            self.errorMessage = "Invalid email or password!"
            self.isAuthenticated = false
        }
        isLoading = false
    }
        
    func logout() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 3_200_000_000)
        
        isAuthenticated = false
        currentUser = nil
        email = ""
        password = ""
        errorMessage = nil
        
        UserDefaults.standard.removeObject(forKey: userInfoKey)
        Authentication.shared.clearCredentials()
        isLoading = false
        print("Logged out successfully")
    }
    
    
    private func persistCurrentUserToDefaults(_ user: AuthModel) {
        do {
            let data = try JSONEncoder().encode(user)
            UserDefaults.standard.set(data, forKey: userInfoKey)
        } catch {
            print("Failed to persist user: \(error)")
        }
    }
    
    private func loadPersistedUser() {
        guard let data = UserDefaults.standard.data(forKey: userInfoKey) else { return }
        do {
            let user = try JSONDecoder().decode(AuthModel.self, from: data)
            currentUser = user
            isAuthenticated = true
            
            if Authentication.shared.hasAccessToken() {
                print("User persisted and credentials found - staying logged in")
            } else {
                currentUser = nil
                isAuthenticated = false
                UserDefaults.standard.removeObject(forKey: userInfoKey)
                print("No valid credentials found - clearing user data")
            }
        } catch {
            print("Failed to load persisted user: \(error)")
        }
    }
    func getUserRole() -> UserRoles {
        guard let role = currentUser?.payload.role else {
            return .student
        }
        switch role {
        case "admin": return .admin
        case "staff": return .staff
        case "student": return .student
        default: return .student
        }
    }
    
    func getAccessToken() -> String?{
        guard let token = currentUser?.payload.accessToken else{
            return nil
        }
        return token
    }

    func getCurrentUserFromDefaults() -> AuthModel? {
        guard let data = UserDefaults.standard.data(forKey: userInfoKey) else { return nil }
        do {
            return try JSONDecoder().decode(AuthModel.self, from: data)
        } catch {
            print("Failed to decode user from UserDefaults: \(error)")
            return nil
        }
    }
}

