import SwiftUI

struct LeaveTab: View {
    @StateObject private var notifications = StudentNotificationViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        if notifications.notificationsMockData.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(notifications.notificationsMockData) { notification in
                        Button{
                           // call update status api
                        }label: {
                            NotificationCard(
                                description: notification.description,
                                userName: notification.userName,
                                userProfile: notification.userProfile,
                                timeStemp: notification.timeStemp,
                                isRead: notification.isRead
                            )
                        }
                    }
                }
            }
        }
    }
}
