import Foundation

final class NotificationService: NotificationServiceProtocol{
    
    static let shared = NotificationService()
    private init(){}
    
    func getAllNotifications() async throws -> [StudentNotificationModel] {
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.notification,
            type: StudentNotificationModel.self,
            method: HTTPMethod.GET,
            requiresAuth: true
        )
        return [response]
    }
}
