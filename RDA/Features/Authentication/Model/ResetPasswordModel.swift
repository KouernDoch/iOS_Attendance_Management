import SwiftUI
class ResetPasswordModel: Codable {
    let message, status, requestedTime: String

    init(message: String, status: String, requestedTime: String) {
        self.message = message
        self.status = status
        self.requestedTime = requestedTime
    }
}
