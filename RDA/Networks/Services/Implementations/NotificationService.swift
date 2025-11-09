import Foundation

final class NotificationService: NotificationServiceProtocol{
    
    static let shared = NotificationService()
    private init(){}
    
    // student notification impl
    func getAllStudentNotifications(page: Int) async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getAllStudentNotificationsWithPagination(page: Int) async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func getMyRequestStudentNotification(page: Int) async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.myRequestNotification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getMyRequestStudentNotificationWithPagination(page: Int) async throws -> StudentNotificationResponse {
        return try await NetworkManager.shared.fetchData(
            from: APIEndpoints.myRequestNotification(page: page),
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
    }
    
    func  getPermissionStudentNotification() async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification,
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getLeaveStudentNotification() async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification,
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getOvertimeStudentNotification() async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification,
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    // staff notification impl
    func getAllStaffNotifications(page: Int) async throws -> [StaffNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification(page: page),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getMyRequestStaffNotification() async throws -> [StaffNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.myRequestNotification(page: 1),
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getPermissionStaffNotification() async throws -> [StaffNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.permissionNotification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getLeaveStaffNotification() async throws -> [StaffNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.leaveNotification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getOvertimeStaffNotification() async throws -> [StaffNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.overtimeNotification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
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
