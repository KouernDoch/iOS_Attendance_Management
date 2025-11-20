import Foundation

class AuthModel: Codable {
    let message, status, requestedTime: String?
    let payload: AuthPayload?
    init(message: String, status: String, requestedTime: String, payload: AuthPayload) {
        self.message = message
        self.status = status
        self.requestedTime = requestedTime
        self.payload = payload
    }
}
struct AuthPayload: Codable {
    let accessToken, refreshToken, role: String?
}
