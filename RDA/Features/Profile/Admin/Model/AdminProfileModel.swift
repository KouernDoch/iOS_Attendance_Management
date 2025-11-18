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
    let role: String?
    let imageURL: String?
    let phoneNumber, location, joined,university: String?
    
    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case phoneNumber = "phone_number"
        case location
        case joined = "Joined"
        case university
    }
}
