import SwiftUI

struct AdminPermissionTab: View {
    @State var notifications: [AdminNotificationModel]
    @Binding var permissionNoticBadge: Int?
    @ObservedObject var viewModel: AdminNotificationViewModel
    @State private var selectedNotification: AdminNotificationModel?
    @State private var userRoles: UserRoles = .student
    
    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical, showsIndicators: false){
                VStack(){
                    ForEach(
                        Array(notifications.enumerated()),
                        id: \.element.notificationID
                    ) { index, notification in
                        Button {
//                            notifications[index].isRead = true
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
            .navigationDestination(item: $selectedNotification, destination: { _ in
//                OvertimeDetailRequestView(role: userRoles, mockDataViewModel: mockDataViewModel)
            })
        }

    }
}
