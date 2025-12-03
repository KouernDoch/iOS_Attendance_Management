import SwiftUI

struct StaffNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @ObservedObject var notifications: StaffNotificationViewModel
    @State private var selectedTab: NotificationTabStaff = .all
    
    @State var allNoticBadge: Int?
    @State var myReqNoticBadge: Int?
    @State var permissionNoticBadge: Int?
    @State var leaveNoticBadge: Int?
    @State var overtimeNoticBadge: Int?
    @State var announcementNoticBadge: Int?
    
    // Shared state for navigation
    @State private var selectedNotification: StaffNotificationModel?
    
    // State for announcement sheet
    @State private var showAnnouncementSheet = false
    @State private var selectedAnnouncement: StaffNotificationModel?
    
    // ViewModels for detail views
    @StateObject private var leaveViewModel = LeaveRequestViewModel()
    
    init(notifications: StaffNotificationViewModel) {
        self.notifications = notifications
    }
    
    var body: some View {
        ZStack{
            Color(colorScheme == .light ? Color.background : Color.clear)
                .ignoresSafeArea(.all)
            VStack{
                // notification navigation
                StaffNotificationTab(
                    selectedTab: $selectedTab,
                    allNoticBadge: $allNoticBadge,
                    myReqNoticBadge: $myReqNoticBadge,
                    permissionNoticBadge: $permissionNoticBadge,
                    leaveNoticBadge: $leaveNoticBadge,
                    overtimeNoticBadge: $overtimeNoticBadge,
                    announcementNoticBadge: $announcementNoticBadge,
                    viewModel: notifications
                )

                // notification container
                TabView(selection: $selectedTab) {
                    StaffAllTab(
                        notifications: $notifications.all,
                        allNoticBadge: $allNoticBadge,
                        isLoading: notifications.isLoading,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStaff.all)

                    StaffMyRequestTab(
                        notifications: $notifications.myRequest,
                        myReqNoticBadge: $myReqNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStaff.myRequest)

                    StaffPermissionTab(
                        notifications: $notifications.permission,
                        permissionNoticBadge: $permissionNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStaff.permission)

                    StaffLeaveTab(
                        notifications: $notifications.leave,
                        leaveNoticBadge: $leaveNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStaff.leave)

                    StaffOvertimeTab(
                        notifications: $notifications.overtime,
                        overtimeNoticBadge: $overtimeNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStaff.overtime)
                    
                    StaffAnnouncementTab(
                        notifications: $notifications.announcement,
                        announcementNoticBadge: $announcementNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStaff.announcement)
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
        .onChange(of: badgeCountKey) { oldValue, newValue in
            updateAllBadgeCounts()
        }
        .onChange(of: selectedNotification) { oldValue, newValue in
            if let notification = newValue, notification.notificationType == "ANNOUNCEMENT" {
                selectedAnnouncement = notification
                showAnnouncementSheet = true
                // Reset selectedNotification to nil to allow re-selection
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    selectedNotification = nil
                }
            }
        }
        .sheet(isPresented: $showAnnouncementSheet) {
            if let announcement = selectedAnnouncement {
                NotificationAnnouncementDetailStaff(notification: announcement)
                    .environmentObject(LanguageManager.shared)
                    .presentationDetents([.medium, .large])
            }
        }
        .navigationDestination(item: $selectedNotification) { notification in
            // Filter out ANNOUNCEMENT type as it's handled by sheet
            if notification.notificationType == "ANNOUNCEMENT" {
                EmptyView()
            } else {
                switch notification.notificationType {
                case "LEAVE":
                    NotificationLeaveDetail(
                        role: UserRoles.staff,
                        notificationRelateId: notification.relatedEntityId ?? ""
                    )
                case "PERMISSION":
                    NotificationPermissionDetail(
                        role: UserRoles.staff,
                        notificationRelateId: notification.relatedEntityId ?? ""
                    )
                case "OVERTIME":
                    NotificationOvertimeDetail(
                        role: UserRoles.staff,
                        notificationRelateId: notification.relatedEntityId ?? "",
                        senderId: notification.sender.userID
                    )
                default:
                    EmptyView()
                }
            }
        }
        .edgesIgnoringSafeArea(.bottom)
    }
    
    // Computed property to watch all read counts at once for better performance
    private var badgeCountKey: BadgeCountKey {
        BadgeCountKey(
            all: notifications.readCountAll,
            myRequest: notifications.readCountMyRequest,
            permission: notifications.readCountPermission,
            leave: notifications.readCountLeave,
            overtime: notifications.readCountOvertime,
            announcement: notifications.readCountAnnouncement
        )
    }
    
    private func updateAllBadgeCounts() {
        allNoticBadge = notifications.badgeCountAll
        myReqNoticBadge = notifications.badgeCountMyRequest
        permissionNoticBadge = notifications.badgeCountPermission
        leaveNoticBadge = notifications.badgeCountLeave
        overtimeNoticBadge = notifications.badgeCountOvertime
        announcementNoticBadge = notifications.badgeCountAnnouncement
    }
}

// Helper struct for watching badge count changes
private struct BadgeCountKey: Equatable {
    let all: Int
    let myRequest: Int
    let permission: Int
    let leave: Int
    let overtime: Int
    let announcement: Int
}
