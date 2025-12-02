import Foundation

protocol OvertimeNotificationDetailProtocol {
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> NotificationStaffOvertimeDetailResponse
    func getStudentOvertimeNotificationDetail(notificationID: String) async throws -> NotificationOvertimeDetailResponse
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> AdminNotificationDetailResponse
}

protocol AdminNotificationDetailProtocol {
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> AdminNotificationDetailResponse
}

