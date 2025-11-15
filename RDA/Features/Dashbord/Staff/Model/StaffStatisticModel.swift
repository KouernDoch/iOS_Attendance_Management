

import Foundation

struct StaffStatisticModel: Codable {
    let message, status, requestedTime: String
    let payload: StaffStatisticModelPayload
}

// MARK: - Payload
struct StaffStatisticModelPayload: Codable {
    let staffStats: StaffStatisticModelStaffStats
}

// MARK: - StaffStats
struct StaffStatisticModelStaffStats: Codable {
    let present, late, absent, specialLeave: Int
    let annualLeave, sickLeave: Int
    let totalAttendance: Double
}
