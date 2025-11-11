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
                        notifications: $notifications.all,
                        allNoticBadge: $allNoticBadge,
                        isLoading: notifications.isLoading,
                        viewModel: notifications
                    )
                    .tag(NotificationTabStudent.all)

                    StudentMyRequestTab(
                        notifications: $notifications.myRequest,
                        myReqNoticBadge: $myReqNoticBadge,
                        viewModel: notifications
                    )
                    .tag(NotificationTabStudent.myRequest)

                    StudentPermissionTab(
                        notifications: $notifications.permission,
                        permissionNoticBadge: $permissionNoticBadge,
                        viewModel: notifications
                    )
                    .tag(NotificationTabStudent.permission)

                    StudentLeaveTab(
                        notifications: $notifications.leave,
                        leaveNoticBadge: $leaveNoticBadge,
                        viewModel: notifications
                    )
                    .tag(NotificationTabStudent.leave)

                    StudentOvertimeTab(
                        notifications: $notifications.overtime,
                        overtimeNoticBadge: $overtimeNoticBadge,
                        viewModel: notifications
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
            if notifications.all.isEmpty && !notifications.isLoading {
                notifications.isLoading = true
            }
            Task {
                await notifications.fetchAll()
                // cal number of notic
                await MainActor.run {
                    updateAllBadgeCounts()
                }
            }
        }
        .onChange(of: notifications.all) {
            allNoticBadge = notifications.all.filter { !$0.isRead }.count
        }
        .onChange(of: notifications.myRequest) {
            myReqNoticBadge = notifications.myRequest.filter { !$0.isRead }.count
        }
        .onChange(of: notifications.permission) {
            permissionNoticBadge = notifications.permission.filter { !$0.isRead }.count
        }
        .onChange(of: notifications.leave) {
            leaveNoticBadge = notifications.leave.filter { !$0.isRead }.count
        }
        .onChange(of: notifications.overtime) {
            overtimeNoticBadge = notifications.overtime.filter { !$0.isRead }.count
        }
    }
    
    private func updateAllBadgeCounts() {
        allNoticBadge = notifications.all.filter { !$0.isRead }.count
        myReqNoticBadge = notifications.myRequest.filter { !$0.isRead }.count
        permissionNoticBadge = notifications.permission.filter { !$0.isRead }.count
        leaveNoticBadge = notifications.leave.filter { !$0.isRead }.count
        overtimeNoticBadge = notifications.overtime.filter { !$0.isRead }.count
    }
}

#Preview {
//    NotificationView()
    ContentView()
        .environmentObject(LanguageManager.shared)
}
