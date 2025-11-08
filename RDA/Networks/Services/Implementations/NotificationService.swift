import Foundation

final class NotificationService: NotificationServiceProtocol{
    
    static let shared = NotificationService()
    private init(){}
    
    func getAllStudentNotifications() async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification,
            type: NotificationResponse.self,
            method: HTTPMethod.GET,
            requiresAuth: true
        )
        return response.payload.items
    }
}
