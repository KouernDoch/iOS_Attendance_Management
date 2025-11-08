import Foundation
struct ChangePasswordRequest: Codable {
    let oldPassword, newPassword, confirmPassword: String
}
