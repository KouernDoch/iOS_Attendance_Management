import Foundation

protocol OvertimeNotificationDetailProtocol {
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> NotificationStaffOvertimeDetailResponse
    func getStudentOvertimeNotificationDetail(notificationID: String) async throws -> NotificationOvertimeDetailResponse
    func getAdminOvertimeNotificationDetailAsStaff(notificationID: String) async throws -> NotificationStaffOvertimeDetailResponse
    func getAdminOvertimeNotificationDetailAsStudent(notificationID: String) async throws -> NotificationOvertimeDetailResponse
}

protocol AdminNotificationDetailProtocol {
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> AdminNotificationDetailResponse
}

