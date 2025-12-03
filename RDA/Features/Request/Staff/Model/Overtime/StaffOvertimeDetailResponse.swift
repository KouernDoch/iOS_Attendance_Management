import Foundation

struct StaffOvertimeDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: StaffOvertimeDetailPayload?
}

struct StaffOvertimeDetailPayload: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [StaffOvertimeDetailCurrentUser]?
    let startTime, endTime: String
    let isWeekday: Bool
    let status: Status
    let isApproved: Bool
    let duration: String?
    let objective: String?
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StudentOvertime]
    let createdAt, updatedAt: String
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, status, isApproved, duration, objective, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt, adminResponseDTO
        case isWeekday = "isWeekday"
    }
}

struct StaffOvertimeDetailCurrentUser: Codable, Hashable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: StaffOvertimeDetailUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo ,createdAt, updatedAt
    }
    
}

struct StaffOvertimeDetailUserInfo: Codable, Hashable {
    let role: String?
    let imageURL: String?
    let university: String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}

