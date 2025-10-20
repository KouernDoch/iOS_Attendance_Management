// UserService.swift

import Foundation
import SwiftUI

final class UserService: UserServiceProtocol {
    static let shared = UserService()
    private init() {}
    
    func login(email: String, password: String) async throws -> AuthModel {
        let loginRequest = LoginRequest(email: email, password: password)
        let response = try await NetworkManager.shared.postData(
            to: APIEndpoints.login,
            body: loginRequest,
            type: AuthModel.self
        )
        
        // Save tokens to Keychain
        Authentication.shared.setCredentials(
            accessToken: response.payload.accessToken,
            refreshToken: response.payload.refreshToken
        )
        
        return response
    }
}
