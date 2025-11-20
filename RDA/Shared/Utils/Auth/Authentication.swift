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
    }
    
    static let shared = Authentication()
    private let keychain = KeychainWrapper.standard
    
    @Published var loggedIn: Bool = false
    
    private init() {
        loggedIn = hasAccessToken()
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
        
        DispatchQueue.main.async {
            self.loggedIn = true
        }
    }
    
    func refreshToken(accessToken: String, refreshToken: String){
        KeychainWrapper.standard.set(accessToken, forKey: KeychainKey.accessToken.rawValue)
        KeychainWrapper.standard.set(refreshToken, forKey: KeychainKey.refreshToken.rawValue)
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
