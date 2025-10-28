import SwiftUI

struct AdminNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedTab: NotificationTabAdmin = .all
    @StateObject private var notifications = AdminNotificationViewModel()
    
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
                    allNoticBadge: allNoticBadge,
                    myReqNoticBadge: nil,
                    permissionNoticBadge: permissionNoticBadge,
                    leaveNoticBadge:leaveNoticBadge,
                    overtimeNoticBadge: overtimeNoticBadge
                )

                // notification container
                TabView(selection: $selectedTab) {
                    AllTab(notifications: notifications.notificationsMockData
                           ,allNoticBadge: $allNoticBadge)
                        .tag(NotificationTabAdmin.all)
                    PermissionTab(notifications: notifications.notificationsMockData, permissionNoticBadge: $permissionNoticBadge)
                        .tag(NotificationTabAdmin.permission)

                    LeaveTab(notifications: notifications.notificationsMockData,
                             leaveNoticBadge: $leaveNoticBadge
                    )
                        .tag(NotificationTabAdmin.leave)

                    OvertimeTab(notifications: notifications.notificationsMockData,
                                overtimeNoticBadge: $overtimeNoticBadge
                    )
                        .tag(NotificationTabAdmin.overtime)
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
