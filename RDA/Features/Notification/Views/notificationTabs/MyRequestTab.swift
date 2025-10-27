import SwiftUI

struct MyRequestTab: View {
    @StateObject private var notifications = StudentNotificationViewModel()
    
    var body: some View {
        if notifications.notificationsMockData.isEmpty{
            NoneNotification()
        }else{
//            ScrollView(.vertical){
//                LazyVStack(){
//                    ForEach(notifications.notificationsMockData) { notification in
//                        Button{
//                           // call update status api
//                        }label: {
//                            NotificationCard(
//                                description: notification.description,
//                                userName: notification.userName,
//                                userProfile: notification.userProfile,
//                                timeStemp: notification.timeStemp,
//                                isRead: notification.isRead
//                            )
//                        }
//                    }
//                }
//            }
            NoneNotification()
        }
    }
}

//#Preview {
//    MyRequestTab()
//}
