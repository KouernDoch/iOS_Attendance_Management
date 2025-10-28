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
                NotificationTab(
                    selectedTab: $selectedTab,
                    allNoticBadge: notifications.notificationsMockData.count,
                    myReqNoticBadge: notifications.notificationsMockData.count,
                    permissionNoticBadge: notifications.notificationsMockData.count,
                    leaveNoticBadge: notifications.notificationsMockData.count,
                    overtimeNoticBadge: notifications.notificationsMockData.count
                )

                // notification container
                TabView(selection: $selectedTab) {
                    AllTab(notifications: notifications.notificationsMockData, allNoticBadge: $allNoticBadge)
                        .tag(NotificationTabStudent.all)

                    MyRequestTab(notifications: notifications.notificationsMockData, myReqNoticBadge: $myReqNoticBadge)
                        .tag(NotificationTabStudent.myRequest)

                    PermissionTab(notifications: notifications.notificationsMockData, permissionNoticBadge: $permissionNoticBadge)
                        .tag(NotificationTabStudent.permission)

                    LeaveTab(notifications: notifications.notificationsMockData, leaveNoticBadge: $leaveNoticBadge)
                        .tag(NotificationTabStudent.leave)

                    OvertimeTab(notifications: notifications.notificationsMockData,
                    overtimeNoticBadge: $overtimeNoticBadge)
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
    }
}

#Preview {
//    NotificationView()
    ContentView()
        .environmentObject(LanguageManager.shared)
}
