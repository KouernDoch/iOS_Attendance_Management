import SwiftUI

struct StudentNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @ObservedObject var notifications: StudentNotificationViewModel
    @State private var selectedTab: NotificationTabStudent = .all
    
    @State var allNoticBadge: Int?
    @State var myReqNoticBadge: Int?
    @State var permissionNoticBadge: Int?
    @State var leaveNoticBadge: Int?
    @State var overtimeNoticBadge: Int?
    @State var announcementNoticBadge: Int?
    
    // Shared state for navigation
    @State private var selectedNotification: StudentNotificationModel?
    
    // State for announcement sheet
    @State private var showAnnouncementSheet = false
    @State private var selectedAnnouncement: StudentNotificationModel?
    
    // ViewModels for detail views
    @StateObject private var leaveViewModel = LeaveRequestViewModel()
    
    init(notifications: StudentNotificationViewModel) {
        self.notifications = notifications
    }
    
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
                    overtimeNoticBadge: $overtimeNoticBadge,
                    announcementNoticBadge: $announcementNoticBadge,
                    viewModel: notifications
                )

                // notification container
                TabView(selection: $selectedTab) {
                    StudentAllTab(
                        notifications: $notifications.all,
                        allNoticBadge: $allNoticBadge,
                        isLoading: notifications.isLoading,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStudent.all)

                    StudentMyRequestTab(
                        notifications: $notifications.myRequest,
                        myReqNoticBadge: $myReqNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStudent.myRequest)

                    StudentPermissionTab(
                        notifications: $notifications.permission,
                        permissionNoticBadge: $permissionNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStudent.permission)

                    StudentLeaveTab(
                        notifications: $notifications.leave,
                        leaveNoticBadge: $leaveNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStudent.leave)

                    StudentOvertimeTab(
                        notifications: $notifications.overtime,
                        overtimeNoticBadge: $overtimeNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStudent.overtime)
                    
                    StudentAnnouncementTab(
                        notifications: $notifications.announcement,
                        announcementNoticBadge: $announcementNoticBadge,
                        viewModel: notifications,
                        selectedNotification: $selectedNotification
                    )
                    .tag(NotificationTabStudent.announcement)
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
                NotificationAnnouncementDetail(notification: announcement)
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
                        role: UserRoles.student,
                        notificationRelateId: notification.relatedEntityId ?? ""
                    )
                case "PERMISSION":
                    NotificationPermissionDetail(
                        role: UserRoles.student,
                        notificationRelateId: notification.relatedEntityId ?? "",
                    )
                case "OVERTIME":
                    NotificationOvertimeDetail(
                        role: UserRoles.student,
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
        // Use the badge count properties that track initial count minus read count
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
