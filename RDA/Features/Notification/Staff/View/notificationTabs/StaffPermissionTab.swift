import SwiftUI

struct StaffPermissionTab: View {
    @Binding var notifications: [StaffNotificationModel]
    @Binding var permissionNoticBadge: Int?
    @State private var selectedNotification: StaffNotificationModel?
    @State private var userRoles: UserRoles = .staff

    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical, showsIndicators: false){
                LazyVStack(){
                    ForEach(
                        Array(notifications.enumerated()),
                        id: \.element.notificationID
                    ) { index, notification in
                        Button {
                            permissionNoticBadge = notifications.filter { !$0.isRead }.count
                            selectedNotification = notification
                        } label: {
                            NotificationCard(
                                description: notification.message,
                                userName: notification.sender.userName,
                                userProfile: notification.sender.imageURL ?? "",
                                timeStemp: notification.createdAt,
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
                permissionNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification) { _ in
                // Permission detail view to be implemented
                EmptyView()
            }
        }

    }
}
