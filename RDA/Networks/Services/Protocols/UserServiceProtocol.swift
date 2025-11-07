import Foundation
protocol UserServiceProtocol {
    func login(email: String, password: String, deviceID: String ,fcmToken: String) async throws -> AuthModel
}
