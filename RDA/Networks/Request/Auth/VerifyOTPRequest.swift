import Foundation
struct VerifyOTPRequest: Encodable {
    let email, otp: String
}
