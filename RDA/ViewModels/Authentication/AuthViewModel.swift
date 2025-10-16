import Foundation
import SwiftUI

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    @Published var currentUser: CurrentUser?
    @Published var loginResponse: Auth?
    @Published var isLoading = false
    @Published var isUsingMockData = false
    
    private let userInfoKey = "userInfo"
    
    private let forceMockData = false
    
    init() {
        loadPersistedUser()
    }
    
    func login() async {
        isLoading = true
        errorMessage = nil
        
        if forceMockData {
            print("Using mock data (forced)...")
            useMockData()
            isLoading = false
            return
        }
        
        do {
            let response = try await UserService.shared.login(email: email, password: password)
            loginResponse = response
            currentUser = response.payload.currentUser
            isAuthenticated = true
            isUsingMockData = false
            print("Login successful! Token saved in Keychain.")
            print("User: \(response.payload.currentUser.fullName)")
            persistCurrentUserToDefaults(response.payload.currentUser)
        } catch {
            print("API Error: \(error)")
            // Fallback to mock data when API fails
        }
        
        isLoading = false
    }
    
    private func useMockData() {
        // Create mock user data
        let mockUserInfo = UserInfo(
            role: "admin",
            imageURL: "https://via.placeholder.com/150/0000FF/FFFFFF?text=Student",
            university: "Institute of Technology of Cambodia"
        )
        
        let mockCurrentUser = CurrentUser(
            userID: "mock-user-id-12345",
            fullName: "Mock Student",
            email: email.isEmpty ? "mock@example.com" : email,
            userInfo: mockUserInfo,
            createdAt: "Wednesday, 15 October 2025 21:13:13",
            updatedAt: "Wednesday, 15 October 2025 21:13:10"
        )
        
        let mockPayload = Payload(
            accessToken: "mock-access-token-12345",
            refreshToken: "mock-refresh-token-67890",
            currentUser: mockCurrentUser
        )
        
        let mockResponse = Auth(
            message: "Login successfully (Mock Data).",
            status: "OK",
            requestedTime: "Wednesday, 15 October 2025 21:22:04",
            payload: mockPayload
        )
        
        // Set mock data
        loginResponse = mockResponse
        currentUser = mockCurrentUser
        isAuthenticated = true
        isUsingMockData = true
        
        // Save mock tokens to Keychain
        Authentication.shared.setCredentials(
            accessToken: mockPayload.accessToken,
            refreshToken: mockPayload.refreshToken
        )
        
        // Persist mock user
        persistCurrentUserToDefaults(mockCurrentUser)
        
        print("Mock login successful! User: \(mockCurrentUser.fullName)")
    }
    
    func logout() {
        isAuthenticated = false
        currentUser = nil
        loginResponse = nil
        isUsingMockData = false
        email = ""
        password = ""
        errorMessage = nil
        // Clear tokens from Keychain
        Authentication.shared.clearCredentials()
        // Clear persisted user
        UserDefaults.standard.removeObject(forKey: userInfoKey)
    }
    
    // Method to manually trigger mock data (for testing)
    func loginWithMockData() {
        isLoading = true
        errorMessage = nil
        useMockData()
        isLoading = false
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
        } catch {
            print("Failed to load persisted user: \(error)")
        }
    }
    
    // MARK: - Public Methods to Get Data from UserDefaults
    
    /// Get current user from UserDefaults (returns nil if not found)
    func getCurrentUserFromDefaults() -> CurrentUser? {
        guard let data = UserDefaults.standard.data(forKey: userInfoKey) else { return nil }
        do {
            return try JSONDecoder().decode(CurrentUser.self, from: data)
        } catch {
            print("Failed to decode user from UserDefaults: \(error)")
            return nil
        }
    }
    
    /// Get user's full name from UserDefaults
    func getUserFullName() -> String? {
        return getCurrentUserFromDefaults()?.fullName
    }
    
    /// Get user's email from UserDefaults
    func getUserEmail() -> String? {
        return getCurrentUserFromDefaults()?.email
    }
    
    /// Get user's role from UserDefaults
    func getUserRole() -> String? {
        return getCurrentUserFromDefaults()?.userInfo.role
    }
    
    /// Get user's university from UserDefaults
    func getUserUniversity() -> String? {
        return getCurrentUserFromDefaults()?.userInfo.university
    }
    
    /// Check if user data exists in UserDefaults
    func hasUserDataInDefaults() -> Bool {
        return UserDefaults.standard.data(forKey: userInfoKey) != nil
    }
    
    /// Get raw data from UserDefaults (for debugging)
    func getRawUserData() -> Data? {
        return UserDefaults.standard.data(forKey: userInfoKey)
    }
}
