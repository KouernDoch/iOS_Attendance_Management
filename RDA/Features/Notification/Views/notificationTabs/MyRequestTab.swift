import SwiftUI

struct MyRequestTab: View {
    @StateObject private var notifications = StudentNotificationViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        if notifications.notificationsMockData.isEmpty {
            Image(colorScheme == .dark ? "none_notification_dark" : "none_notification_light")
                .resizable()
                .scaledToFit()
        }else {
//            ForEach(notifications.notificationsMockData) { notification in
//                NotificationCard(
//                    description: notification.description,
//                    userName: notification.userName,
//                    userProfile: notification.userProfile,
//                    timeStemp: notification.timeStemp,
//                    isRead: notification.isRead)
//            }
            Image(colorScheme == .dark ? "none_notification_dark" : "none_notification_light")
                .resizable()
                .scaledToFit()
        }
    }
}
