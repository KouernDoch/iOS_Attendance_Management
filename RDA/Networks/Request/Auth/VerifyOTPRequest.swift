import Foundation
struct VerifyOTPRequest: Encodable {
    let email, otp: String
}

struct SuccessResponse: Codable{
    let message, status, requestedTime: String
}
