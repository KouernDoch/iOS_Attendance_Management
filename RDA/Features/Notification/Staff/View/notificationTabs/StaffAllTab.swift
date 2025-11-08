import SwiftUI

struct StaffAllTab: View {
    @State var notifications: [StaffNotificationModelMock]
    @Binding var allNoticBadge: Int?
    @State private var selectedNotification: StaffNotificationModelMock?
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
            .navigationDestination(item: $selectedNotification, destination: { _ in
//                PermissionDetailRequestView(role: UserRoles.admin, mockDataViewModel: mockDataViewModel)
            })
        }
    }
}
