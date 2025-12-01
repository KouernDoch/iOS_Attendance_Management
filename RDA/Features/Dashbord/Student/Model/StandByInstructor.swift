import Foundation
import SwiftUI

// MARK: - Main Response
struct StandbyInstructorResponse: Codable {
    let message: String
    let status: String
    let requestedTime: String
    let payload: StandbyInstructorResponsePayload
}

struct StandbyInstructorResponsePayload: Codable {
    let items: [StandbyInstructorItem]
    let pagination: PaginationInfo?
}

struct PaginationInfo: Codable {
    let totalElements: Int
    let currentPage: Int
    let pageSize: Int
    let totalPages: Int
}

// MARK: - Standby Instructor Item
struct StandbyInstructorItem: Codable, Identifiable {
    var id: String { standbyInstructorId }
    
    let standbyInstructorId: String
    let dutyDate: String
    let instructor: [StandbyInstructorResponseInstructor]
    let startTime: String
    let endTime: String
    let isWeekday: Bool
    let status: String
    let isApproved: Bool
    let isCompleted: Bool
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StandbyInstructorResponseStudentOvertime]
    let createdAt: String
    let updatedAt: String
    let duration: String?  // Optional - only present in some items
    let objective: String?  // Optional - only present in some items
}

extension StandbyInstructorItem {
    var statusColor: Color {
        switch self.status.uppercased() {
        case "PENDING":
            return .yellow
        case "REJECT":
            return .red
        case "APPROVED":
            return .green
        default:
            return .red
        }
    }
}

// MARK: - Instructor
struct StandbyInstructorResponseInstructor: Codable {
    let userId: String
    let fullName: String?
    let email: String
    let className: String?
    let userInfo: StandbyInstructorUserInfo?
//    let createdAt: String?
//    let updatedAt: String?
}

struct StandbyInstructorUserInfo: Codable {
    let role: String
    let image_url: String?
    let university: String?
}


struct AnyCodable: Codable {}

// MARK: - Student Overtime
struct StandbyInstructorResponseStudentOvertime: Codable {
    let overtimeId: String?
    let requestTime: String?
    let startedTime: String?
    let endedTime: String?
    let objective: String?
    let duration: String?
    let status: String?
    let isWeekDay: Bool?
    let currentUser: StandbyInstructorResponseCurrentUser?
    let createdAt: String?
    let updatedAt: String?
}

// MARK: - Current User (Student)
struct StandbyInstructorResponseCurrentUser: Codable {
    let userId: String
    let fullName: String
    let email: String
    let className: String?
    let userInfo: StandbyInstructorUserInfo
    let createdAt: String?
    let updatedAt: String?
}

struct InstructorResponse: Codable {
    let message, status, requestedTime: String
    let payload: InstructorResponsePayload
}

struct InstructorResponsePayload: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [Instructor]
    let startTime, endTime: String
    let isWeekday: Bool
    let status: String
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StandbyInstructorResponseStudentOvertime]
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, isWeekday, status, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt
    }
}
struct Instructor: Codable {
    let userID, fullName, email: String
    let userInfo: StandbyInstructorUserInfo

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo
    }
}

struct updateCompleteOvertime: Codable {
    let isCompleted: Bool
}
