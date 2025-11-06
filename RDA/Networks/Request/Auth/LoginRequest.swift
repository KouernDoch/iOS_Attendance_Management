import Foundation
struct LoginRequest: Codable {
    let email, password, deviceID, fcmToken: String
    enum CodingKeys: String, CodingKey {
        case email, password
        case deviceID = "deviceId"
        case fcmToken
    }
}
