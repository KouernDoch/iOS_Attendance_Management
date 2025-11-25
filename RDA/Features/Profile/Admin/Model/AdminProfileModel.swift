import Foundation
struct AdminProfileModel: Codable {
    let message, status, requestedTime: String?
    let payload: AdminProfilepayload?
}
struct AdminProfilepayload: Codable {
    let userID, fullName, email, className: String?
    let userInfo: UserInfo?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo, className
    }
}
struct UserInfo: Codable {
    let role: String?
    let imageURL: String?
    let phoneNumber, location, joined, university: String?
    
    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case phoneNumber = "phone_number"
        case location
        case joined = "Joined"
        case university
    }
    
    // Custom init to handle additional unknown properties gracefully
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        role = try container.decodeIfPresent(String.self, forKey: .role)
        imageURL = try container.decodeIfPresent(String.self, forKey: .imageURL)
        phoneNumber = try container.decodeIfPresent(String.self, forKey: .phoneNumber)
        location = try container.decodeIfPresent(String.self, forKey: .location)
        joined = try container.decodeIfPresent(String.self, forKey: .joined)
        university = try container.decodeIfPresent(String.self, forKey: .university)
    }
}
