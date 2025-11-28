import Foundation

struct StaffOvertimeResponse: Codable {
    let message: String
    let status: String
    let requestedTime: String
    let payload: StaffOvertimePayload?
}

struct StaffOvertimePayload: Codable {
    let items: [StandbyInstructorOvertime]
    let pagination: StaffPagination
}

struct StandbyInstructorOvertime: Codable {
    let standbyInstructorId: String
    let dutyDate: String
    let instructor: [StaffOvertimeDetailCurrentUser]?
    let startTime: String
    let endTime: String
    let objective: String?
    let duration: String?
    let isWeekday: Bool
    let status: Status
    let isApproved: Bool
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StudentOvertime]
    let createdAt: String?
    let updatedAt: String?
}

struct StudentOvertime: Codable {
    let overtimeId: String
    let requestTime: String
    let startedTime: String
    let endedTime: String
    let objective: String
    let duration: String
    let status: Status
    let isWeekday: Bool
    let currentUser: OvertimeResponseCurrentUser?
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case overtimeId, requestTime, startedTime, endedTime, objective, duration, status
        case isWeekday = "isWeekDay"
        case currentUser, createdAt, updatedAt
    }
}


struct StaffPagination: Codable {
    let totalElements: Int
    let currentPage: Int
    let pageSize: Int
    let totalPages: Int
}
