import Foundation
import SwiftKeychainWrapper

class Authentication: ObservableObject {
    
    struct Credentials {
        var accessToken: String?
        var refreshToken: String?
        var role: String?
    }
    
    enum KeychainKey: String {
        case accessToken
        case refreshToken
        case role
    }
    
    static let shared: Authentication = Authentication()
    private let keychain: KeychainWrapper = KeychainWrapper.standard
    
    @Published var loggedIn: Bool = false
    @Published var role: String = ""
    
    private init() {
        loggedIn = hasAccessToken()
    }
    
    func getCredentials() -> Credentials {
        return Credentials(
            accessToken: keychain.string(forKey: KeychainKey.accessToken.rawValue),
            refreshToken: keychain.string(forKey: KeychainKey.refreshToken.rawValue),
            role: keychain.string(forKey: KeychainKey.role.rawValue)
        )
    }
    
    func setCredentials(accessToken: String, refreshToken: String, role: String) {
        keychain.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
        keychain.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
        keychain.set(role, forKey: KeychainKey.role.rawValue)
        
        DispatchQueue.main.async {
            self.loggedIn = true
        }
    }
    
    func hasAccessToken() -> Bool {
        return getCredentials().accessToken != nil
    }
    
    func getAccessToken() -> String? {
        return getCredentials().accessToken
    }

    func getRefreshToken() -> String? {
        return getCredentials().refreshToken
    }
    
    func getRole()-> String?{
        return getCredentials().role
    }

    func logout() {
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.accessToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.refreshToken.rawValue)
        KeychainWrapper.standard.removeObject(forKey: KeychainKey.role.rawValue)
        
        DispatchQueue.main.async {
            self.loggedIn = false
        }
    }
    
    func clearCredentials() {
        logout()
    }
    
}
