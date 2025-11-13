

import Foundation

struct StudentStatisticModel: Codable {
    let message, status, requestedTime: String
    let payload: StudentStatisticModelPayload
}

struct StudentStatisticModelPayload: Codable {
    let studentStats: StatisticModelStudentStats
}

struct StatisticModelStudentStats: Codable {
    let present, late, absent, leaveEarly: Int
    let goOutSide, leave, warning: Int
    let score: Double
}
