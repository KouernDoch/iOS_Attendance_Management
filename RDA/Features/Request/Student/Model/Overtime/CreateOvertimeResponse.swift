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
    let fullName,className: String
    let userInfo: UserInfo
}



