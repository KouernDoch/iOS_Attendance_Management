
import Foundation

// MARK: - Welcome
struct AdminStatisticModel: Codable {
    let message, status, requestedTime: String
    let payload: AdminStatisticModelPayload
}

// MARK: - Payload
struct AdminStatisticModelPayload: Codable {
    let adminStats: AdminStatisticModelAdminStats
}

// MARK: - AdminStats
struct AdminStatisticModelAdminStats: Codable {
    let studentPresent, studentLate, studentAbsent, staffPresent: Int
    let staffLate, staffAbsent, totalStudent, totalStaff: Int
}
