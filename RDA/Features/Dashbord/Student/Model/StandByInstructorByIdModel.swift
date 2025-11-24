import Foundation

// MARK: - Main Response
struct StandByInstructorByIdResponse: Codable {
    let message: String
    let status: String
    let requestedTime: String
    let payload: StandbyInstructorResponsePayload
}

struct StandByInstructorByIdModelPayload: Codable {
    let standbyInstructorId: String
    let dutyDate: String
    let instructor: [StandbyInstructorResponseInstructor]
    let startTime: String
    let endTime: String
    let isWeekday: Bool
    let status: String
    let isApproved: Bool
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StandbyInstructorResponseStudentOvertime]
    let createdAt: String
    let updatedAt: String
}
