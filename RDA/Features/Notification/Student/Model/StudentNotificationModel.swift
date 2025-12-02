import SwiftUI

struct StudentNotificationModel: Codable, Hashable {
    let notificationID: String
    let sender: StudentSender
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

struct StudentSender: Codable, Equatable, Hashable {
    let userID: String
    let userName: String
    let imageURL: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
    }
}

struct StudentNotificationResponse: Codable {
    let message: String?
    let status: String?
    let requestedTime: String?
    let payload: StudentNotificationPayload
}

struct StudentNotificationPayload: Codable {
    let items: [StudentNotificationModel]
    let pagination: StudentNotificationPagination?
}

struct StudentNotificationPagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
    
    var hasMore: Bool {
        currentPage < totalPages
    }
}
