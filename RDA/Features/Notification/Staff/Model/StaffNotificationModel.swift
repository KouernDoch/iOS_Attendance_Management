import SwiftUI

struct StaffNotificationModel: Codable, Hashable {
    let notificationID: String
    let sender: StaffSender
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

struct StaffSender: Codable, Equatable, Hashable {
    let userID: String
    let userName: String
    let imageURL: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
    }
}

struct StaffNotificationResponse: Codable {
    let message: String?
    let status: String?
    let requestedTime: String?
    let payload: StaffNotificationPayload
}

struct StaffNotificationPayload: Codable {
    let items: [StaffNotificationModel]
    let pagination: StaffNotificationPagination?
}

struct StaffNotificationPagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
    
    var hasMore: Bool {
        currentPage < totalPages
    }
}
