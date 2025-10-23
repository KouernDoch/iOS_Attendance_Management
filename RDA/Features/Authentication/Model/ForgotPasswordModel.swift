import Foundation
class ForgotPasswordModel: Codable {
    let message: String
    let status: String
    let requestedTime: String
    init(message: String, status: String, requestedTime: String) {
        self.message = message
        self.status = status
        self.requestedTime = requestedTime
    }
}
