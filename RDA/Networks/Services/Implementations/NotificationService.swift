import Foundation

final class NotificationService: NotificationServiceProtocol{
    
    static let shared = NotificationService()
    private init(){}
    
    // student notification impl
    func getAllStudentNotifications(page: Int) async throws -> StudentNotificationResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func getMyRequestStudentNotification(page: Int) async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.myRequestNotification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getPermissionStudentNotification(page: Int) async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getLeaveStudentNotification(page: Int) async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getOvertimeStudentNotification(page: Int) async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    // staff notification impl
    func getAllStaffNotifications(page: Int) async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification(page: page),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getMyRequestStaffNotification(page: Int) async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.myRequestNotification(page: page),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getPermissionStaffNotification(page: Int) async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification(page: page),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getLeaveStaffNotification(page: Int) async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification(page: page),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getOvertimeStaffNotification(page: Int) async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification(page: page),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    // admin notification impl
    func getAllAdminNotifications(page: Int) async throws -> AdminNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.adminNotification(page: page),
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getPermissionAdminNotification(page: Int) async throws -> AdminNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.adminPermissionNotification(page: page),
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getLeaveAdminNotification(page: Int) async throws -> AdminNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.adminLeaveNotification(page: page),
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getOvertimeAdminNotification(page: Int) async throws -> AdminNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.adminOvertimeNotification(page: page),
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    // update nootification status
    func updateNotificationStatus(notificationID: String) async throws -> NotificationStatusResponse {
        return try await NetworkManager.shared.patchData(
            to: APIEndpoints
                .updateNotificationStatus(notificationID: notificationID ),
            requiresAuth: true,
            type: NotificationStatusResponse.self
        )
    }

    func updateNotificationStatusAll() async throws -> NotificationStatusResponse {
        return try await NetworkManager.shared.patchData(
            to: APIEndpoints.updateNotificationStatusAll(),
            requiresAuth: true,
            type: NotificationStatusResponse.self
        )
    }
    
    // notification detail
    func getPermissionNotificationDetail(notificationID: String) async throws -> PermissionDetailNotificationModel {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: PermissionDetailNotificationModel.self,
            requiresAuth: true
        )
    }
    
    func getLeaveNotificationDetail(notificationID: String) async throws -> LeaveDetailNotificationModel {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: LeaveDetailNotificationModel.self,
            requiresAuth: true
        )
    }
    
    // overtime notification details by role
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> StaffOvertimeDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.staffOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: StaffOvertimeDetailResponse.self,
            requiresAuth: true
        )
    }
    
    func getStudentOvertimeNotificationDetail(notificationID: String) async throws -> OvertimeDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.studentOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: OvertimeDetailResponse.self,
            requiresAuth: true
        )
    }
    
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> AdminNotificationDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.adminOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: AdminNotificationDetailResponse.self,
            requiresAuth: true
        )
    }
    
}
