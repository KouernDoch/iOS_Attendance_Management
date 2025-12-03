import SwiftUI

struct NotificationOvertimeDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: NotificationOvertimeDetailPayload?
}

struct NotificationOvertimeDetailPayload: Codable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration: String
    let status: Status
    let isWeekDay: Bool
    let currentUser: NotificationOvertimeDetailCurrentUser?
    let adminResponseDTO: AdminResponseDTO?
    let instructorStandbys: [NotificationInstructorStandby]
    let className, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser, adminResponseDTO, instructorStandbys, className, createdAt, updatedAt
    }
}

struct NotificationOvertimeDetailCurrentUser: Codable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: NotificationOvertimeDetailUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}

struct NotificationOvertimeDetailUserInfo: Codable {
    let role: String?
    let imageURL: String?
    let university: String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}

struct NotificationInstructorStandby: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [NotificationInstructorStudentStandby]
    let startTime, endTime: String
    let isApproved: Bool

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, isApproved
    }
}

struct NotificationInstructorStudentStandby: Codable {
    let fullName, className: String?
}

struct NotificationStaffOvertimeDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: NotificationStaffOvertimeDetailPayload?
}

struct NotificationStaffOvertimeDetailPayload: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [NotificationStaffOvertimeDetailCurrentUser]?
    let startTime, endTime: String
    let isWeekday: Bool
    let status: Status
    let isApproved: Bool
    let duration: String?
    let objective: String?
    let adminResponseDTO: AdminResponseDTO?
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [NotificationStudentOvertime]
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, status, isApproved, duration, objective, adminResponseDTO, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt
        case isWeekday = "isWeekday"
    }
}

struct NotificationStaffOvertimeDetailCurrentUser: Codable, Hashable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: NotificationStaffOvertimeDetailUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}

struct NotificationStaffOvertimeDetailUserInfo: Codable, Hashable {
    let role: String?
    let imageURL: String?
    let university: String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}

struct NotificationStudentOvertime: Codable {
    let overtimeId: String
    let requestTime: String
    let startedTime: String
    let endedTime: String
    let objective: String
    let duration: String
    let status: Status
    let isWeekday: Bool
    let currentUser: NotificationOvertimeDetailCurrentUser?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case overtimeId, requestTime, startedTime, endedTime, objective, duration, status
        case isWeekday = "isWeekDay"
        case currentUser, createdAt, updatedAt
    }
}

