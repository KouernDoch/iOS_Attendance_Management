import SwiftUI

struct AdminNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab: NotificationTabAdmin = .all
    @StateObject private var notifications = AdminNotificationViewModel()
    
    @State var allNoticBadge: Int?
    @State var permissionNoticBadge: Int?
    @State var leaveNoticBadge: Int?
    @State var overtimeNoticBadge: Int?
    
    // Shared state for navigation
    @State private var selectedNotification: AdminNotificationModel?
    
    // ViewModels for detail views
    @StateObject private var leaveViewModel = LeaveRequestViewModel()
    @StateObject private var permissionViewModel = PermissionViewModel()
    @StateObject private var overtimeViewModel = OvertimeRequestViewModel()
    
    var body: some View {
        ZStack{
            Color(colorScheme == .light ? Color.background : Color.clear)
                .ignoresSafeArea(.all)
            VStack{
                // notification navigation
                AdminNotificationTab(
                    selectedTab: $selectedTab,
                    allNoticBadge: $allNoticBadge,
                    permissionNoticBadge: $permissionNoticBadge,
                    leaveNoticBadge: $leaveNoticBadge,
                    overtimeNoticBadge: $overtimeNoticBadge,
                    viewModel: notifications
                )

                // notification container
                TabView(selection: $selectedTab) {
                    AdminAllTab(
                        notifications: $notifications.all,
                        allNoticBadge: $allNoticBadge,
                        isLoading: notifications.isLoading,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabAdmin.all)

                    AdminPermissionTab(
                        notifications: $notifications.permission,
                        permissionNoticBadge: $permissionNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabAdmin.permission)

                    AdminLeaveTab(
                        notifications: $notifications.leave,
                        leaveNoticBadge: $leaveNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabAdmin.leave)

                    AdminOvertimeTab(
                        notifications: $notifications.overtime,
                        overtimeNoticBadge: $overtimeNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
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
            ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: {
                                dismiss()
                            }) {
                                Image(systemName: "chevron.backward")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(Color.primary)
                                    .padding(8)
                                    .background(Color.clear)
                            }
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
        .onChange(of: notifications.readCountPermission) {
            updateAllBadgeCounts()
        }
        .onChange(of: notifications.readCountLeave) {
            updateAllBadgeCounts()
        }
        .onChange(of: notifications.readCountOvertime) {
            updateAllBadgeCounts()
        }
        .navigationDestination(item: $selectedNotification) { notification in
            switch notification.notificationType {
            case "LEAVE":
                LeaveDetailRequestView(
                    role: UserRoles.admin,
                    leaveId: notification.relatedEntityId ?? "",
                    leaveViewModel: leaveViewModel,
                    isNotification: true
                )
            case "PERMISSION":
                PermissionDetailRequestView(
                    role: UserRoles.admin,
                    permissionId: notification.relatedEntityId ?? "",
                    permissionViewModel: permissionViewModel,
                    isNotification: true
                )
            case "OVERTIME":
                OvertimeDetailRequestView(
                    role: "admin",
                    overtimeId: notification.relatedEntityId ?? "",
                    overtimeViewModel: overtimeViewModel,
                    isNotification: true
                )
            default:
                EmptyView()
            }
        }
    }
    
    private func updateAllBadgeCounts() {
        // Use the badge count properties that track initial count minus read count
        allNoticBadge = notifications.badgeCountAll
        permissionNoticBadge = notifications.badgeCountPermission
        leaveNoticBadge = notifications.badgeCountLeave
        overtimeNoticBadge = notifications.badgeCountOvertime
    }
}
