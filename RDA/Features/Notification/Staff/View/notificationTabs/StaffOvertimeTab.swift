import SwiftUI

struct StaffOvertimeTab: View {
    @State var notifications: [StaffNotificationModelMock]
    @Binding var overtimeNoticBadge: Int?
    @State private var selectedNotification: StaffNotificationModelMock?
    @State private var userRoles: UserRoles = .student
    @StateObject var mockDataViewModel: MockDataViewModel = MockDataViewModel()
    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(Array(notifications.enumerated()), id: \.element.id) { index, notification in
                        Button {
                            notifications[index].isRead = true
                            overtimeNoticBadge = notifications.filter { !$0.isRead }.count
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
                .onChange(of: notifications) { oldValue, newValue in
                    overtimeNoticBadge = notifications.count
                }
                .navigationDestination(item: $selectedNotification, destination: { _ in
                    OvertimeDetailRequestView(role: userRoles, mockDataViewModel: mockDataViewModel)
                })
            }
        }

    }
}
