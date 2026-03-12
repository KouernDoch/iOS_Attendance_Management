import Foundation

struct ScheduleResponse: Codable {
    let message, status, requestedTime: String
    let payload: SchedulePayload
}

struct SchedulePayload: Codable {
    let items: [ScheduleItem]
    let pagination: SchedulePagination
}

struct ScheduleItem: Codable, Hashable {
    let standbyInstructorID, dutyDate: String
    let instructor: [StandByInstructor]
    let startTime, endTime: String
    let isWeekday: Bool
    let status: String
    let isApproved: Bool
    let isCompleted: Bool
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StudentsWithOT]
    let createdAt, updatedAt: String
    let duration, objective: String?

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, isWeekday, status, isApproved, isCompleted, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt, duration, objective
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(standbyInstructorID)
    }
    
    static func == (lhs: ScheduleItem, rhs: ScheduleItem) -> Bool {
        return lhs.standbyInstructorID == rhs.standbyInstructorID
    }
}

struct StandByInstructor: Codable, Hashable {
    let userID: String
    let fullName: String
    let email: String
    let userInfo: StandByInstructorUserInfo
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName
        case email
        case userInfo
        case createdAt
        case updatedAt
    }
}

struct StandByInstructorUserInfo: Codable, Hashable {
    let role: String
    let imageURL: String?
    let phoneNumber: String?
    let username : String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case phoneNumber = "phone_number"
        case username
    }
}

struct ScheduleAdditionalProp: Codable, Hashable {
}

struct StudentsWithOT: Codable, Hashable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration, status: String
    let isWeekDay: Bool
    let currentUser: CurrentUser

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser
    }
}

struct CurrentUser: Codable, Hashable {
    let userID, fullName, email: String
    let userInfo: CurrentUserUserInfo

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo
    }
}

struct CurrentUserUserInfo: Codable, Hashable {
    let role: String
    let imageURL: String?
    let phoneNumber: String?
    let username : String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case phoneNumber = "phone_number"
        case username
    }
}

struct SchedulePagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
}

enum ScheduleStatus: String, CaseIterable, Codable{
    case Padding
    case Rejected
    case Approved
}

enum Shift: String, CaseIterable, Codable{
    case Morning
    case Afternoon
}

enum DayType: String, CaseIterable, Codable{
    case Weekday
    case Weekend
}
