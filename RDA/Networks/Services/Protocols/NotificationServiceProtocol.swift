import Foundation

protocol NotificationServiceProtocol{
    // student notification protocol
    func getAllStudentNotifications(page: Int) async throws -> StudentNotificationResponse
    func getMyRequestStudentNotification(page: Int) async throws -> StudentNotificationResponse
    func getPermissionStudentNotification() async throws -> StudentNotificationResponse
    func getLeaveStudentNotification() async throws -> StudentNotificationResponse
    func getOvertimeStudentNotification() async throws -> StudentNotificationResponse
    
    // staff notification protocol
    func getAllStaffNotifications(page: Int) async throws -> StaffNotificationResponse
    func getMyRequestStaffNotification(page: Int) async throws -> StaffNotificationResponse
    func getPermissionStaffNotification() async throws -> StaffNotificationResponse
    func getLeaveStaffNotification() async throws -> StaffNotificationResponse
    func getOvertimeStaffNotification() async throws -> StaffNotificationResponse
    
    // admin notification protocol
    func getAllAdminNotifications(page: Int) async throws -> [AdminNotificationModel]
    func getPermissionAdminNotification() async throws -> [AdminNotificationModel]
    func getLeaveAdminNotification() async throws -> [AdminNotificationModel]
    func getOvertimeNotification() async throws -> [AdminNotificationModel]
    
}

