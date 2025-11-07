import Foundation

protocol NotificationServiceProtocol{
    func getAllNotifications() async throws -> [StudentNotificationModel]
}

