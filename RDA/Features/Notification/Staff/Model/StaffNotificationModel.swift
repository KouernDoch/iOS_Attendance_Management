import SwiftUI

struct StaffNotificationModel: Identifiable, Codable, Hashable {
    var id = UUID()
    let description: String
    let userName: String
    let userProfile: String
    let timeStemp: String
    var isRead: Bool
}
