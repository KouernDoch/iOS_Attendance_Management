import Foundation
struct AdminProfileModel: Codable {
    let message, status, requestedTime: String?
    let payload: AdminProfilepayload?
}
struct AdminProfilepayload: Codable {
    let userID, fullName, email: String?
    let userInfo: UserInfo?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo
    }
}
struct UserInfo: Codable {
    let role, imageURL, university: String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}
