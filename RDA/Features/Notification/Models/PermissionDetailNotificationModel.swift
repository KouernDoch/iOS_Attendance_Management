import SwiftUI

struct PermissionDetailNotificationModel: Codable {
    let message, status, requestedTime: String
    let payload: PermissionDetailNotification
}

struct PermissionDetailNotification: Codable {
    let permissionID: String
    let appUser: AppUser?
    let categoryType, requestDate, requestTime: String
    let shift: ShiftType
    let reason: String
    var status: Status
    let adminResponseDTO: AdminResponseDTO?
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt, adminResponseDTO
    }
}
