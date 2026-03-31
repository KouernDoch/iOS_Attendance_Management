import Foundation
import SwiftUI
import FirebaseMessaging
import SwiftKeychainWrapper

struct EmptyResponse: Decodable {}
final class UserService: UserServiceProtocol {    
    static let shared = UserService()
    private init() {}
    
    func loginWithTestMode(email: String, password: String, deviceID: String, fcmToken: String) async throws -> AuthModel {
        let loginRequest = LoginRequest(
            email: email,
            password: password,
            deviceID: deviceID,
            fcmToken: fcmToken
        )
        let response = try await NetworkManager.shared.postData(
            to: APIEndpoints.login,
            body: loginRequest,
            type: AuthModel.self
        )
        Authentication.shared.setCredentials(
            accessToken: response.payload?.accessToken,
            refreshToken: response.payload?.refreshToken,
            role: response.payload?.role,
            deviceID: deviceID,
            fcmToken: fcmToken
        )
        return response
    }
    
    func login(email: String, password: String) async throws -> AuthModel {
        // Re-drive APNs registration and wait for `didRegisterForRemoteNotificationsWithDeviceToken`
        // (via `Authentication.persistAPNsDeviceToken`) before relying on Keychain deviceID.
        let apnsDeviceID = await Authentication.shared.awaitAPNsDeviceIDRegistration(timeoutSeconds: 15)
        let deviceID = apnsDeviceID ?? Authentication.shared.ensureDeviceID()

        let newFCMToken = try await refreshFCMTokenV2()

        let fcmToken = newFCMToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (Authentication.shared.getCredentials().fcmToken ?? "unknown")
            : newFCMToken

        let loginRequest = LoginRequest(
            email: email,
            password: password,
            deviceID: deviceID,
            fcmToken: fcmToken
        )
        
        let response = try await NetworkManager.shared.postData(
            to: APIEndpoints.login,
            body: loginRequest,
            type: AuthModel.self
        )
         
        Authentication.shared.setCredentials(
            accessToken: response.payload?.accessToken,
            refreshToken: response.payload?.refreshToken,
            role: response.payload?.role,
            deviceID: deviceID,
            fcmToken: fcmToken
        )
        
        return response
    }
    
    func refreshToken(refreshToken: String) async throws -> AuthModel{
        let request = LogoutRequest(refreshToken: refreshToken)
        let response = try await NetworkManager.shared.postData(
            to: APIEndpoints.refreshToken,
            body: request,
            type: AuthModel.self
        )
        Authentication.shared.refreshToken(accessToken: response.payload?.accessToken ?? "", refreshToken: response.payload?.refreshToken ?? "")
        return response
    }
    
    func logout() async throws -> LogoutModel? {
        let refreshToken = Authentication.shared.getCredentials().refreshToken ?? ""
  
        let logoutRequest = LogoutRequest(refreshToken: refreshToken)
        let response = try await NetworkManager.shared.deleteData(
            to: APIEndpoints.logout,
            body: logoutRequest,
            requiresAuth: false,
            type: LogoutModel.self,
        )
        
        return response
    }
    
    func forgotPassword(email: String) async throws -> ForgotPasswordModel{
        let request = ForgotPasswordRequest(email: email)
        let respone = try await NetworkManager.shared.postData(to: APIEndpoints.forgotPassword, body: request, type: ForgotPasswordModel.self)
        return respone
    }
    
    func verifyOPT(email: String, otp: String) async throws -> VerifyOTPModel{
        let request = VerifyOTPRequest(email: email, otp: otp)
        let respone = try await NetworkManager.shared.postData(to: APIEndpoints.verifyOTP, body: request, type: VerifyOTPModel.self)
        return respone
    }
    
    func resetPassword(email: String, newPassword: String, confirmPassword: String) async throws -> ResetPasswordModel {
        let request = ResetPasswordRequest(email: email, newPassword: newPassword, confirmPassword: confirmPassword)
        let response = try await NetworkManager.shared.postData(to: APIEndpoints.resetPassword, body: request, type: ResetPasswordModel.self)
        return response
    }
    
    func changePassword(oldPassword: String, newPassword: String, confirmPassword: String) async throws -> ChangePasswordModel {
        let request = ChangePasswordRequest(oldPassword: oldPassword, newPassword: newPassword, confirmPassword: confirmPassword)
        let response = try await NetworkManager.shared.postData(to: APIEndpoints.changePassword, body: request, requiresAuth: true, type: ChangePasswordModel.self)
        return response
    }

    func loadAdminProfile() async throws -> AdminProfileModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.userInfo, method: .GET, type: AdminProfileModel.self, requiresAuth: true)
        return response
    }
    
    func varifyPIN(pin: String) async throws -> PINCodeResponse{
        let request = VerifyPINCodeRequest(pin: pin)
        let response = try await NetworkManager.shared.postData(to: APIEndpoints.verifyPINCode, body: request, requiresAuth: true, type: PINCodeResponse.self)
        return response
    }
    func createPIN(pin: String, confirmPIN: String) async throws -> PINCodeResponse {
        let request = PINCodeRequest(pin: pin, confirmPin: confirmPIN)
        let response = try await NetworkManager.shared.patchData(to: APIEndpoints.createPINCode, body: request, requiresAuth: true, type: PINCodeResponse.self)
        return response
    }
    func updatePIN(pin: String, confirmPIN: String) async throws -> PINCodeResponse {
        let request = PINCodeRequest(pin: pin, confirmPin: confirmPIN)
        let response = try await NetworkManager.shared.patchData(to: APIEndpoints.updatePINCode, body: request, requiresAuth: true, type: PINCodeResponse.self)
        return response
    }
    func checkStatus() async throws -> PINCodeResponse{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.checkPINStatus, method: .GET, type: PINCodeResponse.self, requiresAuth: true)
        return response
    }
    func submitSpacial(message: String, isSpecial: Bool) async throws -> SpacialResponse{
        guard var components = URLComponents(string: "\(APIEndpoints.baseURL)/setting/specialAnnouncement") else {
            throw NetworkError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "message", value: message),
            URLQueryItem(name: "isSpecial", value: isSpecial ? "true" : "false")
        ]
        guard let urlString = components.url?.absoluteString else {
            throw NetworkError.invalidURL
        }
        let response = try await NetworkManager.shared.postData(to: urlString, requiresAuth: true, type: SpacialResponse.self)
        return response
    }
    
    func getSpacial() async throws -> SpacialResponse{
        let response = try await NetworkManager.shared.fetchData(from: "\(APIEndpoints.baseURL)/setting/getIsSpecialAnnouncement", method: .GET, type: SpacialResponse.self, requiresAuth: true)
        return response
    }
    
    func refreshFCMToken(){
        Messaging.messaging().deleteToken() { error in
            if let error = error{
                print("Can't refresh FCM Token: \(error.localizedDescription)")
            }else{
                print("FCM Token deleted successfull!")
                Messaging.messaging().token { newToken, error in
                    if let error = error{
                        print("Can't get new FCM Token: \(error.localizedDescription)")
                    }else if let newToken = newToken{
                        KeychainWrapper.standard.set(newToken, forKey: Authentication.KeychainKey.fcmToken.rawValue)
                        DispatchQueue.main.async {
                            UIApplication.shared.registerForRemoteNotifications()
                        }
                    }
                }
            }
        }
    }
    func refreshFCMTokenV2() async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
                Messaging.messaging().deleteToken { error in
                    if let error = error {
                        continuation.resume(throwing: error)
                        return
                    }
                    Messaging.messaging().token { newToken, error in
                        if let error = error {
                            continuation.resume(throwing: error)
                            return
                        }

                        guard let newToken = newToken else {
                            continuation.resume(throwing: NSError(domain: "FCM", code: -1))
                            return
                        }

                        KeychainWrapper.standard.set(
                            newToken,
                            forKey: Authentication.KeychainKey.fcmToken.rawValue
                        )

                        DispatchQueue.main.async {
                            UIApplication.shared.registerForRemoteNotifications()
                        }
                        continuation.resume(returning: newToken)
                    }
                }
            }
        
    }

}
