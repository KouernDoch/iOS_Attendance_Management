import SwiftUI

struct AdminNotificationModelMock: Identifiable, Codable, Hashable {
    var id = UUID()
    let description: String
    let userName: String
    let userProfile: String
    let timeStemp: String
    var isRead: Bool
}

struct AdminNotificationModel: Codable {
    let notificationID: String
    let sender: AdminSender
    let message, notificationType: String
    let isRead: Bool
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case notificationID = "notificationId"
        case sender, message, notificationType, isRead, createdAt, updatedAt
    }
}

struct AdminSender: Codable {
    let userID, userName: String
    let imageURL: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
    }
}

struct AdminNotificationResponse: Codable {
    let payload: AdminNotificationPayload
}

struct AdminNotificationPayload: Codable {
    let items: [AdminNotificationModel]
}
