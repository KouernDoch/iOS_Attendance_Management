import Foundation
import SwiftUI

// MARK: - Model
struct AttendanceStudentStatisticsModel: Codable {
    let message, status, requestedTime: String
    let payload: AttendanceStatisticsStudentModelPayload
}

struct AttendanceStatisticsStudentModelPayload: Codable {
    let studentStats: AttendanceStatisticsModelPayload?
}

struct AttendanceStatisticsModelPayload: Codable {
    let present, late, absent, leaveEarly: Int
    let goOutSide, leave, score, warning: Int
}
