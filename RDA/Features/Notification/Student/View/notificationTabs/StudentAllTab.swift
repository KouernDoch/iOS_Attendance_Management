import SwiftUI

struct StudentAllTab: View {
    @State var notifications: [StudentNotificationModel]
    @Binding var allNoticBadge: Int?
    @State private var selectedNotification: StudentNotificationModel?
    @State private var userRoles: UserRoles = .student
    
    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(Array(notifications.enumerated()), id: \.element.id) { index, notification in
                        Button {
                            notifications[index].isRead = true
                            allNoticBadge = notifications.filter { !$0.isRead }.count
                            selectedNotification = notification
                        } label: {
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
            .onChange(of: notifications) { oldValue, newValue in
                allNoticBadge = notifications.count
            }
            .navigationDestination(item: $selectedNotification, destination: { _ in
                PermissionDetailRequestView(role: UserRoles.admin, permissionViewModel: PermissionViewModel())
            })
        }
    }
}
