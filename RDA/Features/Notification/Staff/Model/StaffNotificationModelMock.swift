import SwiftUI

struct StaffNotificationModelMock: Identifiable, Codable, Hashable {
    var id = UUID()
    let description: String
    let userName: String
    let userProfile: String
    let timeStemp: String
    var isRead: Bool
}

struct StaffNotificationModel: Codable {
    let notificationID: String
    let sender: StaffSender
    let message, notificationType: String
    let isRead: Bool
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case notificationID = "notificationId"
        case sender, message, notificationType, isRead, createdAt, updatedAt
    }
}

struct StaffSender: Codable {
    let userID, userName: String
    let imageURL: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
    }
}

struct StaffNotificationResponse: Codable {
    let payload: StaffNotificationPayload
}

struct StaffNotificationPayload: Codable {
    let items: [StaffNotificationModel]
}

