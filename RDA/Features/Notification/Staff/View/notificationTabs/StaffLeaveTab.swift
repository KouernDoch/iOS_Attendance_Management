import SwiftUI

struct StaffLeaveTab: View {
    @Binding var notifications: [StaffNotificationModel]
    @Binding var leaveNoticBadge: Int?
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
                            leaveNoticBadge = notifications.filter { !$0.isRead }.count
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
                leaveNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) { oldValue, newValue in
                leaveNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification, destination: { _ in
                // Leave detail view to be implemented
                EmptyView()
            })
        }
    }
}
