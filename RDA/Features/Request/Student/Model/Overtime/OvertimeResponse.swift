import Foundation

struct OvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: OvertimeResponsePayload
}

struct OvertimeResponsePayload: Codable {
    let items: [OvertimeResponseItem]
    let pagination: OvertimeResponsePagination
}

struct OvertimeResponseItem: Codable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration: String
    let status: Status
    let isWeekDay: Bool
    let currentUser: OvertimeResponseCurrentUser
    let className, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser, className, createdAt, updatedAt
    }
}

struct OvertimeResponseCurrentUser: Codable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: UserInfo
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo ,createdAt, updatedAt
    }
}

struct OvertimeResponsePagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
}

