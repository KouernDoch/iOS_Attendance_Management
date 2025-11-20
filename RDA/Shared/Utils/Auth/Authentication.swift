//import Foundation
//import SwiftKeychainWrapper
//
//class Authentication: ObservableObject {
//    
//    struct Credentials {
//        var accessToken: String?
//        var refreshToken: String?
//        var role: String?
//        var deviceID: String?
//        var fcmToken: String?
//    }
//    
//    enum KeychainKey: String {
//        case accessToken
//        case refreshToken
//        case role
//        case deviceID
//        case fcmToken
//    }
//    
//    static let shared: Authentication = Authentication()
//    private let keychain: KeychainWrapper = KeychainWrapper.standard
//    
//    @Published var loggedIn: Bool = false
//    
//    private init() {
//        loggedIn = hasAccessToken()
//    }
//    
//    func getCredentials() -> Credentials {
//        return Credentials(
//            accessToken: keychain.string(forKey: KeychainKey.accessToken.rawValue),
//            refreshToken: keychain.string(forKey: KeychainKey.refreshToken.rawValue),
//            role: keychain.string(forKey: KeychainKey.role.rawValue),
//            deviceID: keychain.string(forKey: KeychainKey.deviceID.rawValue),
//            fcmToken: keychain.string(forKey: KeychainKey.fcmToken.rawValue)
//        )
//    }
//    
//    func setCredentials(accessToken: String, refreshToken: String, role: String, deviceID: String, fcmToken: String) {
//        keychain.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
//        keychain.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
//        keychain.set(role, forKey: KeychainKey.role.rawValue)
//        keychain.set(deviceID, forKey: KeychainKey.role.rawValue)
//        
//        DispatchQueue.main.async {
//            self.loggedIn = true
//        }
//    }
//    
//    func hasAccessToken() -> Bool {
//        return getCredentials().accessToken != nil
//    }
//    
//    func getAccessToken() -> String? {
//        return getCredentials().accessToken
//    }
//
//    func getRefreshToken() -> String? {
//        return getCredentials().refreshToken
//    }
//    
//    func getRole()-> String?{
//        return getCredentials().role
//    }
//
//    func logout() {
//        KeychainWrapper.standard.removeObject(forKey: KeychainKey.accessToken.rawValue)
//        KeychainWrapper.standard.removeObject(forKey: KeychainKey.refreshToken.rawValue)
//        KeychainWrapper.standard.removeObject(forKey: KeychainKey.role.rawValue)
//        KeychainWrapper.standard.removeObject(forKey: KeychainKey.deviceID.rawValue)
//        KeychainWrapper.standard.removeObject(forKey: KeychainKey.fcmToken.rawValue)
//        
//        DispatchQueue.main.async {
//            self.loggedIn = false
//        }
//    }
//    
//    func clearCredentials() {
//        logout()
//    }
//    
//}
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
    private let tokenExpirationDays: Double = 0.000694444
    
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
    
    func refreshToken(accessToken: String, refreshToken: String){
        KeychainWrapper.standard.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
        KeychainWrapper.standard.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
    }
    
    private func setTokenExpirationDate() {
        let expirationDate = Date().addingTimeInterval(tokenExpirationDays * 24 * 60 * 60)
        UserDefaults.standard.set(expirationDate, forKey: KeychainKey.tokenExpirationDate.rawValue)
    }
    
    private func getTokenExpirationDate() -> Date? {
        return UserDefaults.standard.object(forKey: KeychainKey.tokenExpirationDate.rawValue) as? Date
    }
    func shouldRefreshToken() -> Bool {
        guard let expirationDate = getTokenExpirationDate() else {
            return true
        }
        
        let timeUntilExpiration = expirationDate.timeIntervalSinceNow
        let oneDayInSeconds: TimeInterval = 24 * 60 * 60
        
        return timeUntilExpiration <= oneDayInSeconds
    }
        
    func daysUntilExpiration() -> Int? {
        guard let expirationDate = getTokenExpirationDate() else {
            return nil
        }
        
        let timeInterval = expirationDate.timeIntervalSinceNow
        return Int(timeInterval / (24 * 60 * 60))
    }
    
    private func setupAutoRefresh() {
        refreshTimer?.invalidate()
        
        if shouldRefreshToken() {
            Task {
                try? await refreshAccessToken()
            }
        }
        
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 24 * 60 * 60, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.shouldRefreshToken() {
                Task {
                    try? await self.refreshAccessToken()
                }
            }
        }
    }
    
    func refreshAccessToken() async throws {
        guard let currentRefreshToken = getRefreshToken() else {
            throw AuthenticationError.noRefreshToken
        }
        
        do {
            let response = try await UserService.shared.refreshToken(refreshToken: currentRefreshToken)
            if response.message == "OK"{
                print("Token refreshed successfully via service")
            }
        } catch {
            if (error as NSError).code == 401 {
                DispatchQueue.main.async { [self] in
                    logout()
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
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.accessToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.refreshToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.role.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.deviceID.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.fcmToken.rawValue)
        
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
