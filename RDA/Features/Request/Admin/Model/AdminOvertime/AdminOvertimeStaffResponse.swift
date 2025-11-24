

import Foundation
struct AdminOvertimeStaffResponse: Codable {
    let message, status, requestedTime: String
    let payload: AdminOvertimeStaffPayload
}

struct AdminOvertimeStaffPayload: Codable {
    let items: [AdminOTItemPayload]
    let pagination: Pagination
}
