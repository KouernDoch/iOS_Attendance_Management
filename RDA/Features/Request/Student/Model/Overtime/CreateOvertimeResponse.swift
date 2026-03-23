import Foundation

struct CreateOvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: CreateOvertimePayload?
}

struct CreateOvertimePayload: Codable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration: String
    let status : Status
    let isWeekDay: Bool
    let currentUser: CreateOvertimeCurrentUser
    let className, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser, className, createdAt, updatedAt
    }
}

struct CreateOvertimeRequestResponse: Codable {
    let requestDate,startedTime,endedTime,objective: String
}

struct CreateOvertimeCurrentUser: Codable {
    let userId,fullName,email,createdAt,updatedAt: String
    let userInfo: UserInfo
}

struct UserInfoV2: Codable {
    let role: String?
    let imageURL,username: String?
    let phoneNumber: String?
    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case phoneNumber = "phone_number"
        case username
    }
}


