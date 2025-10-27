import Foundation
import SwiftUI
import Combine
@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    @Published var currentUser: CurrentUser?
    @Published var isLoading = false
    
    
    @Published var isValidEmail = false
    @Published var isValidPassword = false
    
    @Published var emailError: String?
    @Published var passwordError: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    private let userInfoKey = "userInfo"
    private var cacellables = Set<AnyCancellable>()
    private let mockUsers: [String: (email: String, password: String, role: String, fullName: String)] = [
        "admin": (email: "admin@gmail.com", password: "Admin123", role: "admin", fullName: "Admin User"),
        "student": (email: "student@gmail.com", password: "Student123", role: "student", fullName: "Student User"),
        "staff": (email: "staff@gmail.com", password: "Staff123", role: "staff", fullName: "Staff User")
    ]
    
    init() {
        loadPersistedUser()
        setupValidation()
    }
    
    
//    
//        .map { email -> Bool in
//            guard !email.isEmpty else { return true } // not error when empty
//            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
//            return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
//        }
//        .sink { [weak self] isValid in
//            guard let self = self else { return }
//            self.isValidEmail = isValid
//            // only show error if user has typed something
//            if !self.email.isEmpty {
//                self.errorMessage = isValid ? nil : "Invalid email format"
//            } else {
//                self.errorMessage = nil
//            }
//        }
//        .store(in: &cancellables)

    
    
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
        
        
        
//            .assign(to: \.isValidEmail, on: self)
            .store(in: &cancellables)
        
        $password
            .receive(on: RunLoop.main)
            .removeDuplicates()
            .map { password -> Bool in
                guard !password.isEmpty else{
                    return true
                }
                let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d).{8,}$"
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
//            .assign(to: \.isValidPassword, on: self)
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
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        for (_, userData) in mockUsers {
            if email.lowercased() == userData.email.lowercased() && password == userData.password {
                let mockUser = createMockUser(role: userData.role, fullName: userData.fullName, email: userData.email)
                currentUser = mockUser
                isAuthenticated = true
                persistCurrentUserToDefaults(mockUser)
                
                Authentication.shared.setCredentials(
                    accessToken: "mock-access-token-\(userData.role)",
                    refreshToken: "mock-refresh-token-\(userData.role)"
                )
                
                print("Login successful! User: \(mockUser.fullName) - Role: \(userData.role)")
                isLoading = false
                return
            }
        }
        
        errorMessage = "Invavid email or password!"
        isLoading = false
    }
    
    private func createMockUser(role: String, fullName: String, email: String) -> CurrentUser {
        let mockUserInfo = UserInfo(
            role: role,
            imageURL: "https://ik.imagekit.io/vfwwuqb8c/student5.png?updatedAt=1760629751498",
            university: "Institute of Technology of Cambodia"
        )
        
        return CurrentUser(
            userID: "mock-\(role)-\(UUID().uuidString.prefix(8))",
            fullName: fullName,
            email: email,
            userInfo: mockUserInfo,
            createdAt: "Wednesday, 15 October 2025 21:13:13",
            updatedAt: "Wednesday, 15 October 2025 21:13:10"
        )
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
    
    private func persistCurrentUserToDefaults(_ user: CurrentUser) {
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
            let user = try JSONDecoder().decode(CurrentUser.self, from: data)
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
    
    
    func getUserFullName() -> String? {
        return currentUser?.fullName
    }
    
    func getUserEmail() -> String? {
        return currentUser?.email
    }
    
    func getUserRole() -> UserRoles {
        switch currentUser?.userInfo.role{
        case "admin": return .admin
        case "staff": return .staff
        case "student": return .student
        default: return .student
        }
    }

    func getUserUniversity() -> String? {
        return currentUser?.userInfo.university
    }

    func getCurrentUserFromDefaults() -> CurrentUser? {
        guard let data = UserDefaults.standard.data(forKey: userInfoKey) else { return nil }
        do {
            return try JSONDecoder().decode(CurrentUser.self, from: data)
        } catch {
            print("Failed to decode user from UserDefaults: \(error)")
            return nil
        }
    }
}
