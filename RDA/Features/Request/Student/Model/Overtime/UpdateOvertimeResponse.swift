import Foundation

struct UpdateOvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: UpdateOvertimePayload
}

struct UpdateOvertimePayload: Codable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration : String
    let status: Status
    let isWeekDay: Bool
    let currentUser: UpdateOvertimeCurrentUser
    let className, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser, className, createdAt, updatedAt
    }
}

struct UpdateOvertimeRequest: Codable {
    let requestDate, startedTime, endedTime, objective: String
}

struct UpdateOvertimeCurrentUser: Codable {
    let fullName: String
    let userInfo: UserInfo
}

