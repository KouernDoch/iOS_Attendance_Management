
import Foundation

struct OvertimeDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: OvertimeDetailPayload?
}

struct OvertimeDetailPayload: Codable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration: String
    let status: Status
    let isWeekDay: Bool
    let currentUser: OvertimeResponseCurrentUser?
    let instructorStandbys: [InstructorStandby]
    let className, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser, instructorStandbys, className, createdAt, updatedAt
    }
}

struct InstructorStandby: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [InstructorStudentStandby]
    let startTime, endTime: String
    let isApproved: Bool
    let adminResponseDTO : AdminResponseDTO?
    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, isApproved,adminResponseDTO
    }
}


struct InstructorStudentStandby: Codable {
    let fullName,className: String?
}
