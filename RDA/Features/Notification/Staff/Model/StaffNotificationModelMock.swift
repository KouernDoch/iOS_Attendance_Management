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
    let sender: Sender
    let message, notificationType: String
    let isRead: Bool
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case notificationID = "notificationId"
        case sender, message, notificationType, isRead, createdAt, updatedAt
    }
}
