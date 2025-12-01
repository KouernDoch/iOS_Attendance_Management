import Foundation

protocol NotificationServiceProtocol{
    // student notification protocol
    func getAllStudentNotifications(page: Int) async throws -> StudentNotificationResponse
    func getMyRequestStudentNotification(page: Int) async throws -> StudentNotificationResponse
    func getPermissionStudentNotification(page: Int) async throws -> StudentNotificationResponse
    func getLeaveStudentNotification(page: Int) async throws -> StudentNotificationResponse
    func getOvertimeStudentNotification(page: Int) async throws -> StudentNotificationResponse
    
    // staff notification protocol
    func getAllStaffNotifications(page: Int) async throws -> StaffNotificationResponse
    func getMyRequestStaffNotification(page: Int) async throws -> StaffNotificationResponse
    func getPermissionStaffNotification(page: Int) async throws -> StaffNotificationResponse
    func getLeaveStaffNotification(page: Int) async throws -> StaffNotificationResponse
    func getOvertimeStaffNotification(page: Int) async throws -> StaffNotificationResponse
    
    // admin notification protocol
    func getAllAdminNotifications(page: Int) async throws -> AdminNotificationResponse
    func getPermissionAdminNotification(page: Int) async throws -> AdminNotificationResponse
    func getLeaveAdminNotification(page: Int) async throws -> AdminNotificationResponse
    func getOvertimeAdminNotification(page: Int) async throws -> AdminNotificationResponse
    
    // update notification status
    func updateNotificationStatus(notificationID: String) async throws -> NotificationStatusResponse
    func updateNotificationStatusAll() async throws -> NotificationStatusResponse
    
    // permission notification detail
    func getPermissionNotificationDetail(notificationID: String) async throws -> PermissionDetailNotificationModel
    
    // leave notification detail
    func getLeaveNotificationDetail(notificationID: String) async throws -> LeaveDetailNotificationModel
    
    // overtime notification
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> StaffOvertimeDetailResponse
    func getStudentOvertimeNotificationDetail(notificationID: String) async throws -> OvertimeDetailResponse
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> AdminNotificationDetailResponse
    
}

