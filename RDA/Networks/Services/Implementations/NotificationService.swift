import Foundation

final class NotificationService: NotificationServiceProtocol{
    
    static let shared = NotificationService()
    private init(){}
    
    func getAllStudentNotifications() async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification,
            method: HTTPMethod.GET,
            type: StudentNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    
    func getAllStaffNotifications() async throws -> [StaffNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification,
            method: HTTPMethod.GET,
            type: StaffNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
    func getAllAdminNotifications() async throws -> [AdminNotificationModel] {
        let response = try  await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification,
            method: HTTPMethod.GET,
            type: AdminNotificationResponse.self,
            requiresAuth: true
        )
        return response.payload.items
    }
}
