import Foundation
import SwiftKeychainWrapper

class Authentication: ObservableObject {
    
    struct Credentials {
        var accessToken: String?
        var refreshToken: String?
        var role: String?
        var deviceID: String?
        var fcmToken: String?
    }
    
    enum KeychainKey: String {
        case accessToken
        case refreshToken
        case role
        case deviceID
        case fcmToken
        case tokenExpirationDate
    }
    
    static let shared = Authentication()
    private let keychain = KeychainWrapper.standard
    private var refreshTimer: Timer?

    @Published var loggedIn: Bool = false
    
    // Change this to 2 days (2880 minutes)
    private let tokenExpirationMinutes: Double = 30 * 24 * 60 // 30 days = 2880 minutes
    
    private init() {
        loggedIn = hasAccessToken()
        if loggedIn {
            setupAutoRefresh()
        }
    }
    
    func getCredentials() -> Credentials {
        Credentials(
            accessToken: keychain.string(forKey: KeychainKey.accessToken.rawValue),
            refreshToken: keychain.string(forKey: KeychainKey.refreshToken.rawValue),
            role: keychain.string(forKey: KeychainKey.role.rawValue),
            deviceID: keychain.string(forKey: KeychainKey.deviceID.rawValue),
            fcmToken: keychain.string(forKey: KeychainKey.fcmToken.rawValue)
        )
    }
    
    func setCredentials(
        accessToken: String?,
        refreshToken: String?,
        role: String?,
        deviceID: String?,
        fcmToken: String?
    ) {
        if let accessToken = accessToken {
            keychain.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
        }
        if let refreshToken = refreshToken {
            keychain.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
        }
        if let role = role {
            keychain.set(role, forKey: KeychainKey.role.rawValue)
        }
        if let deviceID = deviceID {
            keychain.set(deviceID, forKey: KeychainKey.deviceID.rawValue)
        }
        if let fcmToken = fcmToken {
            keychain.set(fcmToken, forKey: KeychainKey.fcmToken.rawValue)
        }
        
        setTokenExpirationDate()
                
        DispatchQueue.main.async {
            self.loggedIn = true
            self.setupAutoRefresh()
        }
    }
    
    func refreshToken(accessToken: String, refreshToken: String) {
        keychain.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
        keychain.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
        setTokenExpirationDate() // IMPORTANT: Reset expiration to 1 minute from now
        print("Tokens updated. Next refresh in \(tokenExpirationMinutes) minute(s)")
    }
    
    private func setTokenExpirationDate() {
        let expirationDate = Date().addingTimeInterval(tokenExpirationMinutes * 60)
        UserDefaults.standard.set(expirationDate, forKey: KeychainKey.tokenExpirationDate.rawValue)
        print("Token will expire at: \(expirationDate)")
    }
    
    private func getTokenExpirationDate() -> Date? {
        return UserDefaults.standard.object(forKey: KeychainKey.tokenExpirationDate.rawValue) as? Date
    }
    
    // For 2 days: Check if token will expire within 1 hour
    func shouldRefreshToken() -> Bool {
        guard let expirationDate = getTokenExpirationDate() else {
            print("No expiration date found, should refresh")
            return true
        }
        
        let timeUntilExpiration = expirationDate.timeIntervalSinceNow
        let bufferSeconds: TimeInterval = 60 * 60 // Refresh 1 hour before expiry
        
        let shouldRefresh = timeUntilExpiration <= bufferSeconds
        
        print("Time until expiration: \(Int(timeUntilExpiration/3600))h, Buffer: \(Int(bufferSeconds/3600))h, Should refresh: \(shouldRefresh)")
        
        if shouldRefresh {
            print("Token expires in \(Int(timeUntilExpiration/3600)) hours, WILL REFRESH NOW!")
        } else {
            print("Token is still valid for \(Int(timeUntilExpiration/3600)) more hours")
        }
        
        return shouldRefresh
    }
    
    // FIXED: Return seconds until expiration for better testing visibility
    func secondsUntilExpiration() -> Int? {
        guard let expirationDate = getTokenExpirationDate() else {
            return nil
        }
        
        let timeInterval = expirationDate.timeIntervalSinceNow
        return Int(timeInterval)
    }
    
    func daysUntilExpiration() -> Int? {
        guard let expirationDate = getTokenExpirationDate() else {
            return nil
        }
        
        let timeInterval = expirationDate.timeIntervalSinceNow
        return Int(timeInterval / (24 * 60 * 60))
    }
    
    // FIXED: Check every 10 seconds (instead of 24 hours) for testing
    private func setupAutoRefresh() {
        refreshTimer?.invalidate()
        
        print("Setting up auto-refresh...")
        
        // Check immediately if refresh is needed
        if shouldRefreshToken() {
            Task {
                try? await refreshAccessToken()
            }
        }
        
        // FIXED: Check every 10 seconds (for testing with 1 minute expiration)
        // For production with 7 days, use: 24 * 60 * 60 (daily check)
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            print("⏱️ Timer check: Should refresh? \(self.shouldRefreshToken())")
            
            if self.shouldRefreshToken() {
                Task {
                    try? await self.refreshAccessToken()
                }
            }
        }
        
        print("Auto-refresh timer started (checking every 10 seconds)")
    }
    
    func refreshAccessToken() async throws {
        guard let currentRefreshToken = getRefreshToken() else {
            print("No refresh token available")
            throw AuthenticationError.noRefreshToken
        }
        
        print("🔄 Attempting to refresh token...",currentRefreshToken)
        
        do {
            let response = try await UserService.shared.refreshToken(refreshToken: currentRefreshToken)
            if response.message == "OK" {
                print("Token refreshed successfully via service")
            }
        } catch {
            print("Token refresh failed: \(error.localizedDescription)")
            if error.localizedDescription == "Invalid refresh token"{
                DispatchQueue.main.async {
                    self.logout()
                }
            }
            
            if (error as NSError).code == 401 {
                print("Refresh token expired, logging out...")
                DispatchQueue.main.async {
                    self.logout()
                }
            }else if (error as NSError).code == 400{
                let code = (error as NSError).code
                
                print("Status UAh: \(code)")
                print("Logout .......................")
                DispatchQueue.main.async {
                    self.logout()
                    print("Logout .......................Ed")
                }
            }
            throw error
        }
    }
    
    func checkAndRefreshIfNeeded() async {
        if shouldRefreshToken() {
            do {
                try await refreshAccessToken()
                print("Token refreshed successfully")
            } catch {
                print("Failed to refresh token: \(error.localizedDescription)")
            }
        }
    }
    
    func hasAccessToken() -> Bool {
        getCredentials().accessToken != nil
    }
    
    func getAccessToken() -> String? {
        getCredentials().accessToken
    }

    func getRefreshToken() -> String? {
        getCredentials().refreshToken
    }
    
    func getRole() -> String? {
        getCredentials().role
    }

    func logout() {
        print("Logging out and clearing all credentials...")
        
        // clean time
        refreshTimer?.invalidate()
        refreshTimer = nil
        
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.accessToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.refreshToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.role.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.deviceID.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.fcmToken.rawValue)
        UserDefaults.standard.removeObject(forKey: KeychainKey.tokenExpirationDate.rawValue)
        
        DispatchQueue.main.async {
            self.loggedIn = false
        }
    }
    
    func clearCredentials() {
        logout()
    }
}

enum AuthenticationError: LocalizedError {
    case noRefreshToken
    case invalidURL
    case invalidResponse
    case invalidResponseData
    case refreshTokenExpired
    case serverError(statusCode: Int)
    
    var errorDescription: String? {
        switch self {
        case .noRefreshToken:
            return "No refresh token available"
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid server response"
        case .invalidResponseData:
            return "Invalid response data"
        case .refreshTokenExpired:
            return "Refresh token has expired"
        case .serverError(let statusCode):
            return "Server error with status code: \(statusCode)"
        }
    }
}

extension Authentication: @unchecked Sendable {}
