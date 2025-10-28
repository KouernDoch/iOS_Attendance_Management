import SwiftUI

struct LeaveTab: View {
    let notifications: [NotificationModel]
    @Binding var leaveNoticBadge: Int?
    @State private var selectedNotification: NotificationModel?
    @State private var userRoles: UserRoles = .student
    
    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(notifications) { notification in
                        Button{
                           // call update status api
                            selectedNotification = notification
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
                .onChange(of: notifications) { oldValue, newValue in
                    leaveNoticBadge = notifications.count
                }
                .navigationDestination(item: $selectedNotification, destination: { _ in
                    LeaveDetailRequestView(role: userRoles)
                })
            }
        }
    }
}
