import SwiftUI

struct StaffPermissionTab: View {
    @State var notifications: [StaffNotificationModel]
    @Binding var permissionNoticBadge: Int?
    @State private var selectedNotification: StaffNotificationModel?
    @State private var userRoles: UserRoles = .staff

    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(Array(notifications.enumerated()), id: \.element.id) { index, notification in
                        Button {
                            notifications[index].isRead = true
                            permissionNoticBadge = notifications.filter { !$0.isRead }.count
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
            .onAppear {
                permissionNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) {
                permissionNoticBadge = notifications.count
            }
            .navigationDestination(item: $selectedNotification) { notification in
                // Permission detail
                EmptyView()
            }
        }

    }
}
