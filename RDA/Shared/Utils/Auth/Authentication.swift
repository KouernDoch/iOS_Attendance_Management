import Foundation
import SwiftKeychainWrapper
import UIKit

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
    private var cachedCredentials = Credentials()
    private let apnsWaiterLock = NSLock()
    private var apnsResumeHandler: ((String) -> Void)?

    @Published var loggedIn: Bool = false
    
    private let tokenExpirationMinutes: Double = 30 * 24 * 60 // 30 days = 2880 minutes
    private let refreshBufferSeconds: TimeInterval = 60 * 60
    private let refreshCheckInterval: TimeInterval = 15 * 60
    
    private init() {
        cachedCredentials = loadCredentialsFromKeychain()
        loggedIn = hasAccessToken()
        if loggedIn {
            setupAutoRefresh()
        }
    }
    
    func getCredentials() -> Credentials {
        if cachedCredentials.accessToken != nil ||
            cachedCredentials.refreshToken != nil ||
            cachedCredentials.role != nil ||
            cachedCredentials.deviceID != nil ||
            cachedCredentials.fcmToken != nil {
            return cachedCredentials
        }
        
        let loaded = loadCredentialsFromKeychain()
        cachedCredentials = loaded
        return loaded
    }
    
    private func loadCredentialsFromKeychain() -> Credentials {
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
        
        cachedCredentials = Credentials(
            accessToken: accessToken ?? cachedCredentials.accessToken,
            refreshToken: refreshToken ?? cachedCredentials.refreshToken,
            role: role ?? cachedCredentials.role,
            deviceID: deviceID ?? cachedCredentials.deviceID,
            fcmToken: fcmToken ?? cachedCredentials.fcmToken
        )
        
        setTokenExpirationDate()
                
        DispatchQueue.main.async {
            self.loggedIn = true
            self.setupAutoRefresh()
        }
    }
    
    func refreshToken(accessToken: String, refreshToken: String) {
        keychain.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
        keychain.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
        cachedCredentials.accessToken = accessToken
        cachedCredentials.refreshToken = refreshToken
        setTokenExpirationDate()
        debugLog("Tokens updated. Next refresh in \(tokenExpirationMinutes) minute(s)")
    }
    
    private func setTokenExpirationDate() {
        let expirationDate = Date().addingTimeInterval(tokenExpirationMinutes * 60)
        UserDefaults.standard.set(expirationDate, forKey: KeychainKey.tokenExpirationDate.rawValue)
        debugLog("Token will expire at: \(expirationDate)")
    }
    
    private func getTokenExpirationDate() -> Date? {
        return UserDefaults.standard.object(forKey: KeychainKey.tokenExpirationDate.rawValue) as? Date
    }
    
    func shouldRefreshToken() -> Bool {
        guard let expirationDate = getTokenExpirationDate() else {
            debugLog("No expiration date found, should refresh")
            return true
        }
        
        let timeUntilExpiration = expirationDate.timeIntervalSinceNow
        
        let shouldRefresh = timeUntilExpiration <= refreshBufferSeconds
        
        debugLog("Time until expiration: \(Int(timeUntilExpiration/3600))h, Buffer: \(Int(refreshBufferSeconds/3600))h, Should refresh: \(shouldRefresh)")
        
        if shouldRefresh {
            debugLog("Token expires in \(Int(timeUntilExpiration/3600)) hours, WILL REFRESH NOW!")
        } else {
            debugLog("Token is still valid for \(Int(timeUntilExpiration/3600)) more hours")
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
    
    private func setupAutoRefresh() {
        refreshTimer?.invalidate()
        
        debugLog("Setting up auto-refresh...")
        
        if shouldRefreshToken() {
            Task {
                try? await refreshAccessToken()
            }
        }
        
        refreshTimer = Timer.scheduledTimer(withTimeInterval: refreshCheckInterval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let shouldRefresh = self.shouldRefreshToken()
            self.debugLog("Timer check: should refresh = \(shouldRefresh)")
            if shouldRefresh {
                Task {
                    try? await self.refreshAccessToken()
                }
            }
        }
        
        debugLog("Auto-refresh timer started (checking every \(Int(refreshCheckInterval)) seconds)")
    }
    
    func refreshAccessToken() async throws {
        guard let currentRefreshToken = getRefreshToken() else {
            debugLog("No refresh token available")
            throw AuthenticationError.noRefreshToken
        }
        
        debugLog("Attempting to refresh token")
        
        do {
            let response = try await UserService.shared.refreshToken(refreshToken: currentRefreshToken)
            if response.message == "OK" {
                debugLog("Token refreshed successfully via service")
            }
        } catch {
            debugLog("Token refresh failed: \(error.localizedDescription)")
            if error.localizedDescription == "Invalid refresh token"{
                DispatchQueue.main.async {
                    self.logout()
                }
            }
            
            if (error as NSError).code == 401 {
                debugLog("Refresh token expired, logging out...")
                DispatchQueue.main.async {
                    self.logout()
                }
            }else if (error as NSError).code == 400{
                let code = (error as NSError).code
                
                debugLog("Status UAh: \(code)")
                debugLog("Logout")
                DispatchQueue.main.async {
                    self.logout()
                    self.debugLog("Logout completed")
                }
            }
            throw error
        }
    }
    
    func checkAndRefreshIfNeeded() async {
        if shouldRefreshToken() {
            do {
                try await refreshAccessToken()
                debugLog("Token refreshed successfully")
            } catch {
                debugLog("Failed to refresh token: \(error.localizedDescription)")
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

    /// Same logic as `AppDelegate.application(_:didRegisterForRemoteNotificationsWithDeviceToken:)`: persist APNs token as `deviceID` and resume any login waiters.
    func persistAPNsDeviceToken(_ deviceToken: Data) {
        let deviceID = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        keychain.set(deviceID, forKey: KeychainKey.deviceID.rawValue)
        cachedCredentials.deviceID = deviceID
        debugLog("APNs deviceID persisted (\(deviceID.count) chars)")

        apnsWaiterLock.lock()
        let handler = apnsResumeHandler
        apnsResumeHandler = nil
        apnsWaiterLock.unlock()
        handler?(deviceID)
    }

    private func trimmedDeviceIDFromKeychain() -> String? {
        let raw = keychain.string(forKey: KeychainKey.deviceID.rawValue)
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    func installAPNsWaiter(_ handler: @escaping (String) -> Void) {
        apnsWaiterLock.lock()
        defer { apnsWaiterLock.unlock() }
        if let existing = trimmedDeviceIDFromKeychain() {
            cachedCredentials.deviceID = existing
            handler(existing)
            return
        }
        apnsResumeHandler = handler
    }

    func cancelAPNsWaiter() {
        apnsWaiterLock.lock()
        apnsResumeHandler = nil
        apnsWaiterLock.unlock()
    }

    /// Re-registers for remote notifications and waits until `persistAPNsDeviceToken` runs (or keychain already has ID). Returns `nil` on timeout.
    func awaitAPNsDeviceIDRegistration(timeoutSeconds: TimeInterval = 15) async -> String? {
        if let existing = trimmedDeviceIDFromKeychain() {
            cachedCredentials.deviceID = existing
            return existing
        }

        return await withCheckedContinuation { (cont: CheckedContinuation<String?, Never>) in
            let finishLock = NSLock()
            var finished = false
            func finish(_ value: String?) {
                finishLock.lock()
                defer { finishLock.unlock() }
                guard !finished else { return }
                finished = true
                cont.resume(returning: value)
            }

            Task { @MainActor in
                installAPNsWaiter { finish($0) }
                UIApplication.shared.registerForRemoteNotifications()
            }

            Task {
                let nanos = UInt64(timeoutSeconds * 1_000_000_000)
                try? await Task.sleep(nanoseconds: nanos)
                cancelAPNsWaiter()
                finish(nil)
            }
        }
    }

    /// Fallback when APNs is unavailable: generate UUID and store in Keychain.
    @discardableResult
    func ensureDeviceID() -> String {
        if let existing = trimmedDeviceIDFromKeychain() {
            cachedCredentials.deviceID = existing
            return existing
        }
        let newID = UUID().uuidString
        keychain.set(newID, forKey: KeychainKey.deviceID.rawValue)
        cachedCredentials.deviceID = newID
        debugLog("deviceID missing — generated fallback UUID and saved to Keychain")
        return newID
    }

    func logout() {
        debugLog("Logging out and clearing all credentials...")
        
        refreshTimer?.invalidate()
        refreshTimer = nil
        
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.accessToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.refreshToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.role.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.deviceID.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.fcmToken.rawValue)
        UserDefaults.standard.removeObject(forKey: KeychainKey.tokenExpirationDate.rawValue)
        cachedCredentials = Credentials()
        
        DispatchQueue.main.async {
            self.loggedIn = false
        }
    }
    
    func clearCredentials() {
        logout()
    }
    
    private func debugLog(_ message: String) {
        #if DEBUG
        print("[Authentication] \(message)")
        #endif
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
