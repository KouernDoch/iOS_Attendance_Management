import Foundation

protocol NotificationServiceProtocol{
    // student notification protocol
    func getAllStudentNotifications(page: Int) async throws -> [StudentNotificationModel]
    func getMyRequestStudentNotification(page: Int) async throws -> [StudentNotificationModel]
    func getPermissionStudentNotification() async throws -> [StudentNotificationModel]
    func getLeaveStudentNotification() async throws -> [StudentNotificationModel]
    func getOvertimeStudentNotification() async throws -> [StudentNotificationModel]
    
    // staff notification protocol
    func getAllStaffNotifications(page: Int) async throws -> [StaffNotificationModel]
    func getMyRequestStaffNotification() async throws -> [StaffNotificationModel]
    func getPermissionStaffNotification() async throws -> [StaffNotificationModel]
    func getLeaveStaffNotification() async throws -> [StaffNotificationModel]
    func getOvertimeStaffNotification() async throws -> [StaffNotificationModel]
    
    // admin notification protocol
    func getAllAdminNotifications(page: Int) async throws -> [AdminNotificationModel]
    func getPermissionAdminNotification() async throws -> [AdminNotificationModel]
    func getLeaveAdminNotification() async throws -> [AdminNotificationModel]
    func getOvertimeNotification() async throws -> [AdminNotificationModel]
    
}

