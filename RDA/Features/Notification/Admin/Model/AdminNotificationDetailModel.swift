import SwiftUI

struct AdminNotificationDetailResponse: Codable {
    let message: String
    let status: String
    let requestedTime: String
    let payload: AdminNotificationDetailPayload
}

struct AdminNotificationDetailPayload: Codable {
    let notificationId: String
    let sender: AdminNotificationDetailSender
    let message: String
    let notificationType: String?
    let relatedEntityId: String?
    let isRead: Bool
    let createdAt: String
    let updatedAt: String
}

struct AdminNotificationDetailSender: Codable {
    let userId: String
    let userName: String
    let imageUrl: String?
}

