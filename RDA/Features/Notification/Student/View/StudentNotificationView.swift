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
            // Only fetch if data hasn't been loaded yet
            if notifications.all.isEmpty && !notifications.isLoading {
                notifications.isLoading = true
                Task {
                    await notifications.fetchAll()
                    // cal number of notic
                    await MainActor.run {
                        updateAllBadgeCounts()
                    }
                }
            } else {
                // Data already exists, just update badge counts
                updateAllBadgeCounts()
            }
        }
        .onChange(of: notifications.readCountAll) {
            updateAllBadgeCounts()
        }
        .onChange(of: notifications.readCountMyRequest) {
            updateAllBadgeCounts()
        }
        .onChange(of: notifications.readCountPermission) {
            updateAllBadgeCounts()
        }
        .onChange(of: notifications.readCountLeave) {
            updateAllBadgeCounts()
        }
        .onChange(of: notifications.readCountOvertime) {
            updateAllBadgeCounts()
        }
    }
    
    private func updateAllBadgeCounts() {
        // Use the badge count properties that track initial count minus read count
        allNoticBadge = notifications.badgeCountAll
        myReqNoticBadge = notifications.badgeCountMyRequest
        permissionNoticBadge = notifications.badgeCountPermission
        leaveNoticBadge = notifications.badgeCountLeave
        overtimeNoticBadge = notifications.badgeCountOvertime
    }
}
