import SwiftUI

struct AdminNotificationModel: Identifiable, Codable {
    var id = UUID()
    let description: String
    let userName: String
    let userProfile: String
    let timeStemp: String
    let isRead: Bool
}
