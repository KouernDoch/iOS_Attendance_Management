import SwiftUI

struct StudentMyRequestTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var myReqNoticBadge: Int?
    @State private var selectedNotification: StudentNotificationModel?
    @State private var userRoles: UserRoles = .student
//    @StateObject var mockDataViewModel: MockDataViewModel = MockDataViewModel()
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
//                            notifications[index].isRead = true
                            myReqNoticBadge = notifications
                                .filter { !$0.isRead }.count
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
                myReqNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) { oldValue, newValue in
                myReqNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification, destination: { _ in
//                    PermissionDetailRequestView(role: UserRoles.admin, mockDataViewModel: mockDataViewModel)
            })
        }
    }
}

