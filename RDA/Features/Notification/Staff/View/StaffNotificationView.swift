import SwiftUI

struct StaffNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedTab: NotificationTabStaff = .all
    @StateObject private var notifications = StaffNotificationViewModel()
    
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
                    myReqNoticBadge: myReqNoticBadge,
                    permissionNoticBadge: permissionNoticBadge,
                    leaveNoticBadge: leaveNoticBadge,
                    overtimeNoticBadge: overtimeNoticBadge
                )

                // notification container
                TabView(selection: $selectedTab) {
                    AllTab(
                        notifications: notifications.notificationsMockData,
                        allNoticBadge: $allNoticBadge
                    )
                        .tag(NotificationTabStaff.all)

                    MyRequestTab(notifications: notifications.notificationsMockData,
                                 myReqNoticBadge: $myReqNoticBadge
                    )
                        .tag(NotificationTabStaff.myRequest)

                    PermissionTab(notifications: notifications.notificationsMockData,
                                  permissionNoticBadge: $permissionNoticBadge
                        )
                        .tag(NotificationTabStaff.permission)

                    LeaveTab(notifications: notifications.notificationsMockData, leaveNoticBadge: $leaveNoticBadge)
                        .tag(NotificationTabStaff.leave)

                    OvertimeTab(notifications: notifications.notificationsMockData, overtimeNoticBadge: $overtimeNoticBadge)
                        .tag(NotificationTabStaff.overtime)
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
