import SwiftUI

struct AdminNotificationModel: Codable, Hashable {
    let notificationID: String
    let sender: AdminSender
    let message: String
    let notificationType: String?
    let relatedEntityId: String?
    let isRead: Bool
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case notificationID = "notificationId"
        case sender, message, notificationType, relatedEntityId, isRead, createdAt, updatedAt
    }
}

struct AdminSender: Codable, Equatable, Hashable {
    let userID: String
    let userName: String
    let imageURL: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
    }
}

struct AdminNotificationResponse: Codable {
    let message: String?
    let status: String?
    let requestedTime: String?
    let payload: AdminNotificationPayload
}

struct AdminNotificationPayload: Codable {
    let items: [AdminNotificationModel]
    let pagination: AdminNotificationPagination?
}

struct AdminNotificationPagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
    
    var hasMore: Bool {
        currentPage < totalPages
    }
}
