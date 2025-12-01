import Foundation
protocol UserServiceProtocol {
    func login(email: String, password: String) async throws -> AuthModel
    func logout() async throws -> LogoutModel?
    func forgotPassword(email: String) async throws -> ForgotPasswordModel
    func verifyOPT(email: String, otp: String) async throws -> VerifyOTPModel
    func resetPassword(email: String, newPassword: String, confirmPassword: String) async throws -> ResetPasswordModel
    func changePassword(oldPassword: String, newPassword: String, confirmPassword: String) async throws -> ChangePasswordModel
    func loadAdminProfile() async throws -> AdminProfileModel
    func varifyPIN(pin: String) async throws -> PINCodeResponse
    func createPIN(pin: String, confirmPIN: String) async throws -> PINCodeResponse
//    func submitSpacial(message: String) -> async throws -> SpacialResponse
}

struct SpacialResponse: Codable {
    let message, status, requestedTime, payload: String
}
