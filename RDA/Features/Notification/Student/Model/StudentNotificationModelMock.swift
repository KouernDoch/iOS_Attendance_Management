import SwiftUI

struct StudentNotificationModelMock: Identifiable, Codable, Hashable {
    var id = UUID()
    let description: String
    let userName: String
    let userProfile: String
    let timeStemp: String
    var isRead: Bool
}

struct StudentNotificationModel: Codable {
    let notificationID: String
    let sender: Sender
    let message, notificationType: String
    let isRead: Bool
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case notificationID = "notificationId"
        case sender, message, notificationType, isRead, createdAt, updatedAt
    }
}

struct Sender: Codable {
    let userID, userName: String
    let imageURL: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
    }
}

struct StudentNotificationResponse: Codable {
    let payload: StudentNotificationPayload
}

struct StudentNotificationPayload: Codable {
    let items: [StudentNotificationModel]
}
