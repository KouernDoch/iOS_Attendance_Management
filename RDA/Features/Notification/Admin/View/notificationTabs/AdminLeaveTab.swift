import SwiftUI

struct AdminLeaveTab: View {
    @State var notifications: [AdminNotificationModel]
    @Binding var leaveNoticBadge: Int?
    @ObservedObject var viewModel: AdminNotificationViewModel
    @State private var selectedNotification: AdminNotificationModel?
    @State private var userRoles: UserRoles = .admin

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
                .onAppear {
                    leaveNoticBadge = notifications.filter { !$0.isRead }.count
                }
                .onChange(of: notifications) { oldValue, newValue in
                    leaveNoticBadge = notifications.filter { !$0.isRead }.count
                }
//                .navigationDestination(item: $selectedNotification, destination: { _ in
//                    LeaveDetailRequestView(role: userRoles, mockDataViewModel: mockDataViewModel)
//                }) Need change some argument
            }
        }
    }
}
