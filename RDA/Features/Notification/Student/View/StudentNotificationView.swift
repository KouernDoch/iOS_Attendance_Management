import SwiftUI

struct StudentNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedTab: NotificationTabStudent = .all
    @StateObject private var notifications = StudentNotificationViewModel()
    
    @State var allNoticBadge: Int?
    @State var myReqNoticBadge: Int?
    @State var permissionNoticBadge: Int?
    @State var leaveNoticBadge: Int?
    @State var overtimeNoticBadge: Int?
    
    var body: some View {
        ZStack{
            Color(colorScheme == .light ? Color.background : Color.clear)
                .ignoresSafeArea(.all)
            VStack{
                // notification navigation
                StudentNotificationTab(
                    selectedTab: $selectedTab,
                    allNoticBadge: $allNoticBadge,
                    myReqNoticBadge: $myReqNoticBadge,
                    permissionNoticBadge: $permissionNoticBadge,
                    leaveNoticBadge: $leaveNoticBadge,
                    overtimeNoticBadge: $overtimeNoticBadge
                )

                // notification container
                TabView(selection: $selectedTab) {
                    StudentAllTab(
                        notifications: notifications.notificationsMockData,
                        allNoticBadge: $allNoticBadge
                    )
                    .tag(NotificationTabStudent.all)

                    StudentMyRequestTab(
                        notifications: notifications.notificationsMockData,
                        myReqNoticBadge: $myReqNoticBadge
                    )
                    .tag(NotificationTabStudent.myRequest)

                    StudentPermissionTab(
                        notifications: notifications.notificationsMockData,
                        permissionNoticBadge: $permissionNoticBadge
                    )
                    .tag(NotificationTabStudent.permission)

                    StudentLeaveTab(
                        notifications: notifications.notificationsMockData,
                        leaveNoticBadge: $leaveNoticBadge
                    )
                    .tag(NotificationTabStudent.leave)

                    StudentOvertimeTab(
                        notifications: notifications.notificationsMockData,
                        overtimeNoticBadge: $overtimeNoticBadge
                    )
                    .tag(NotificationTabStudent.overtime)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
            }
            .padding(.horizontal)
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar{
            ToolbarItem(placement: .navigationBarLeading){
                CustomBackButtonView(icon: "chevron.left")
            }
            ToolbarItem(placement: .principal){
                Text("notification")
                    .bold()
            }
        }
        .onAppear {
            Task {
                await notifications.fetchAllStudentNotification()
                await notifications.fetchMyRequestStudentNotification()
                await notifications.fetchPermissionStudentNotification()
                await notifications.fetchLeaveStudentNotification()
                await notifications.fetchOvertimeStudentNotification()
            }
        }
    }
}

#Preview {
//    NotificationView()
    ContentView()
        .environmentObject(LanguageManager.shared)
}
