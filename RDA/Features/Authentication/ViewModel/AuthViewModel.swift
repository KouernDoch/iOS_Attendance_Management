import Foundation
import SwiftUI

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    @Published var currentUser: CurrentUser?
    @Published var isLoading = false
    
    private let userInfoKey = "userInfo"
    
    // Mock data for different roles
    private let mockUsers: [String: (email: String, password: String, role: String, fullName: String)] = [
        "admin": (email: "admin@gmail.com", password: "admin123", role: "admin", fullName: "Admin User"),
        "student": (email: "student@gmail.com", password: "student123", role: "student", fullName: "Student User"),
        "staff": (email: "staff@gmail.com", password: "staff123", role: "staff", fullName: "Staff User")
    ]
    
    init() {
        loadPersistedUser()
    }
    
    // Simple validation - just check if fields are not empty
    var isFormValid: Bool {
        return !email.isEmpty && !password.isEmpty
    }
    
    func login() async {
        // Simple validation
        guard isFormValid else {
            errorMessage = "Please enter both email and password"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        // Check if credentials match any mock user
        for (_, userData) in mockUsers {
            if email.lowercased() == userData.email.lowercased() && password == userData.password {
                // Create mock user based on role
                let mockUser = createMockUser(role: userData.role, fullName: userData.fullName, email: userData.email)
                currentUser = mockUser
                isAuthenticated = true
                persistCurrentUserToDefaults(mockUser)
                
                // Set credentials in Authentication class to trigger navigation
                Authentication.shared.setCredentials(
                    accessToken: "mock-access-token-\(userData.role)",
                    refreshToken: "mock-refresh-token-\(userData.role)"
                )
                
                print("Login successful! User: \(mockUser.fullName) - Role: \(userData.role)")
                isLoading = false
                return
            }
        }
        
        // If no match found
        errorMessage = "Invalid email or password. Try: admin@example.com/admin123, student@example.com/student123, or staff@example.com/staff123"
        isLoading = false
    }
    
    // Helper function to create mock user based on role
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
    
    func logout() {
        isAuthenticated = false
        currentUser = nil
        email = ""
        password = ""
        errorMessage = nil
        // Clear persisted user
        UserDefaults.standard.removeObject(forKey: userInfoKey)
        // Clear credentials to trigger navigation back to login
        Authentication.shared.clearCredentials()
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
            
            // Check if we have valid credentials for navigation
            if Authentication.shared.hasAccessToken() {
                // Credentials exist, user should be logged in
                print("User persisted and credentials found - staying logged in")
            } else {
                // No credentials, clear user data
                currentUser = nil
                isAuthenticated = false
                UserDefaults.standard.removeObject(forKey: userInfoKey)
                print("No valid credentials found - clearing user data")
            }
        } catch {
            print("Failed to load persisted user: \(error)")
        }
    }
    
    
    // Simple helper functions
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
    
    // Get current user from UserDefaults (for ProfileView compatibility)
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
