import SwiftUI

struct AdminNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @ObservedObject var notifications: AdminNotificationViewModel
    @State private var selectedTab: NotificationTabAdmin = .all
    
    @State var allNoticBadge: Int?
    @State var permissionNoticBadge: Int?
    @State var leaveNoticBadge: Int?
    @State var overtimeNoticBadge: Int?
    
    // Shared state for navigation
    @State private var selectedNotification: AdminNotificationModel?
    
    // ViewModels for detail views
    @StateObject private var leaveViewModel = LeaveRequestViewModel()
    
    init(notifications: AdminNotificationViewModel) {
        self.notifications = notifications
    }
    
    var body: some View {
        ZStack{
            (colorScheme == .light ? Color.background : Color.clear)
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
            // Data should already be loaded from header, just update badge counts
            updateAllBadgeCounts()
        }
        .onChange(of: badgeCountKey) {newValue in
            updateAllBadgeCounts()
        }
        .navigationDestination(isPresented: Binding(
            get: { selectedNotification != nil },
            set: { if !$0 { selectedNotification = nil } }
        )) {
            if let notification = selectedNotification {
                notificationDetailDestination(notification: notification)
            }
        }
        .edgesIgnoringSafeArea(.bottom)
    }
    
    @ViewBuilder
    private func notificationDetailDestination(notification: AdminNotificationModel) -> some View {
        switch notification.notificationType {
        case "LEAVE":
            NotificationLeaveDetail(
                role: UserRoles.admin,
                notificationRelateId: notification.relatedEntityId ?? ""
            )
        case "PERMISSION":
            NotificationPermissionDetail(
                role: UserRoles.admin,
                notificationRelateId: notification.relatedEntityId ?? ""
            )
        case "OVERTIME":
            NotificationOvertimeDetail(
                role: UserRoles.admin,
                notificationRelateId: notification.notificationID,
                senderId: notification.sender.userID
            )
        default:
            EmptyView()
        }
    }
    
    // Computed property to watch all read counts at once for better performance
    private var badgeCountKey: BadgeCountKey {
        BadgeCountKey(
            all: notifications.readCountAll,
            permission: notifications.readCountPermission,
            leave: notifications.readCountLeave,
            overtime: notifications.readCountOvertime
        )
    }
    
    private func updateAllBadgeCounts() {
        // Use the badge count properties that track initial count minus read count
        allNoticBadge = notifications.badgeCountAll
        permissionNoticBadge = notifications.badgeCountPermission
        leaveNoticBadge = notifications.badgeCountLeave
        overtimeNoticBadge = notifications.badgeCountOvertime
    }
}

// Helper struct for watching badge count changes
private struct BadgeCountKey: Equatable {
    let all: Int
    let permission: Int
    let leave: Int
    let overtime: Int
}
