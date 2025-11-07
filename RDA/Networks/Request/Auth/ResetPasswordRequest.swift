import Foundation
struct ResetPasswordRequest: Codable {
    let email, newPassword, confirmPassword: String
}
