import SwiftUI

struct StudentAllTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var allNoticBadge: Int?
    @State var isLoading: Bool
    @State private var selectedNotification: StudentNotificationModel?
    @State private var userRoles: UserRoles = .student

    var body: some View {
        if isLoading {
            VStack {
                Spacer()
                ProgressView()
                    .scaleEffect(1.5)
                Spacer()
            }
        }else {
            if notifications.isEmpty {
                NoneNotification()
            } else {
                ScrollView(.vertical, showsIndicators:  false){
                    LazyVStack(){
                        ForEach(
                            Array(notifications.enumerated()),
                            id: \.element.notificationID
                        ) { index, notification in
                            Button {
    //                            notifications[index].isRead = true
                                allNoticBadge = notifications.filter { !$0.isRead }.count
                                selectedNotification = notification
                            } label: {
                                NotificationCard(
                                    description: notification.message,
                                    userName: notification.sender.userName,
                                    userProfile: notification.sender.imageURL,
                                    timeStemp: notification.createdAt,
                                    isRead: notification.isRead
                                )
                            }
                        }
                    }
                }
                .onAppear {
                    allNoticBadge = notifications.filter { !$0.isRead }.count
                }
    //            .onChange(of: notifications) { oldValue, newValue in
    //                allNoticBadge = notifications.filter { !$0.isRead }.count
    //            }
                .navigationDestination(item: $selectedNotification, destination: { _ in
    //                PermissionDetailRequestView(role: UserRoles.admin, mockDataViewModel: mockDataViewModel)
                })
            }
        }
    }
}
