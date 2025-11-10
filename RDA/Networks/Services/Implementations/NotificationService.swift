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
    
    func getPermissionStudentNotification() async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification,
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getLeaveStudentNotification() async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification,
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getOvertimeStudentNotification() async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification,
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
    
    func getPermissionStaffNotification() async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getLeaveStaffNotification() async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getOvertimeStaffNotification() async throws -> StaffNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    // admin notification impl
    func getAllAdminNotifications(page: Int) async throws -> [AdminNotificationModel] {
        let response = try  await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification(page: page),
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getPermissionAdminNotification() async throws -> [AdminNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification,
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getLeaveAdminNotification() async throws -> [AdminNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification,
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getOvertimeNotification() async throws -> [AdminNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification,
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
}
