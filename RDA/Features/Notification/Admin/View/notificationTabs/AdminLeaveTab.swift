import SwiftUI

struct AdminLeaveTab: View {
    @State var notifications: [AdminNotificationModelMock]
    @Binding var leaveNoticBadge: Int?
    @State private var selectedNotification: AdminNotificationModelMock?
    @State private var userRoles: UserRoles = .student
//    @StateObject var mockDataViewModel: MockDataViewModel = MockDataViewModel()
    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(Array(notifications.enumerated()), id: \.element.id) { index, notification in
                        Button {
                            notifications[index].isRead = true
                            leaveNoticBadge = notifications.filter { !$0.isRead }.count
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
