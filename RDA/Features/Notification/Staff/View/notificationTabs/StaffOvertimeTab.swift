import SwiftUI

struct StaffOvertimeTab: View {
    @State var notifications: [StaffNotificationModel]
    @Binding var overtimeNoticBadge: Int?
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
            }
            .onAppear {
                overtimeNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) { oldValue, newValue in
                overtimeNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification) { notification in
                // Overtime detail
                EmptyView()
            }
        }

    }
}
