import SwiftUI

class StaffNotificationViewModel: ObservableObject {
    
    @Published var all: [StaffNotificationModel] = []
    @Published var myRequest: [StaffNotificationModel] = []
    @Published var permission: [StaffNotificationModel] = []
    @Published var leave: [StaffNotificationModel] = []
    @Published var overtime: [StaffNotificationModel] = []
    @Published var announcement: [StaffNotificationModel] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    
    // Pagination state
    @Published var currentAllPage = 1
    @Published var currentMyRequestPage = 1
    @Published var currentPermissionPage = 1
    @Published var currentLeavePage = 1
    @Published var currentOvertimePage = 1
    @Published var currentAnnouncementPage = 1
    @Published var hasMoreAll: Bool = true
    @Published var hasMoreMyRequest: Bool = true
    @Published var hasMorePermission: Bool = true
    @Published var hasMoreLeave: Bool = true
    @Published var hasMoreOvertime: Bool = true
    @Published var hasMoreAnnouncement: Bool = true
    
    // Track initial unread counts from first page for badge calculation
    @Published var initialUnreadAll: Int = 0
    @Published var initialUnreadMyRequest: Int = 0
    @Published var initialUnreadPermission: Int = 0
    @Published var initialUnreadLeave: Int = 0
    @Published var initialUnreadOvertime: Int = 0
    @Published var initialUnreadAnnouncement: Int = 0
    
    // Track how many have been marked as read
    @Published var readCountAll: Int = 0
    @Published var readCountMyRequest: Int = 0
    @Published var readCountPermission: Int = 0
    @Published var readCountLeave: Int = 0
    @Published var readCountOvertime: Int = 0
    @Published var readCountAnnouncement: Int = 0
    
    func fetchAll() async {
        
        if !isLoading {
            await MainActor.run {
                self.isLoading = true
            }
        }
        
        async let allResponse = NotificationService.shared.getAllStaffNotifications(
            page: 1
        )
        async let myRequestResponse = NotificationService.shared.getMyRequestStaffNotification(
            page: 1
        )
        async let permissionResponse = NotificationService.shared.getPermissionStaffNotification(
            page: 1
        )
        async let leaveResponse = NotificationService.shared.getLeaveStaffNotification(
            page: 1
        )
        async let overtimeResponse = NotificationService.shared.getOvertimeStaffNotification(
            page: 1
        )
        async let announcementResponse = NotificationService.shared.getAnnouncementStaffNotification(
            page: 1
        )
        
        do {
            let allResult = try await allResponse
            let myRequestResult = try await myRequestResponse
            let permissionResult = try await permissionResponse
            let leaveResult = try await leaveResponse
            let overtimeResult = try await overtimeResponse
            let announcementResult = try await announcementResponse
            
            await MainActor.run {
                self.all = allResult.payload.items
                self.myRequest = myRequestResult.payload.items
                self.permission = permissionResult.payload.items
                self.leave = leaveResult.payload.items
                self.overtime = overtimeResult.payload.items
                self.announcement = announcementResult.payload.items
                self.currentAllPage = 1
                self.currentMyRequestPage = 1
                self.currentPermissionPage = 1
                self.currentLeavePage = 1
                self.currentOvertimePage = 1
                self.currentAnnouncementPage = 1
                
                // Store initial unread counts from first page only
                self.initialUnreadAll = allResult.payload.items.filter { !$0.isRead }.count
                self.initialUnreadMyRequest = myRequestResult.payload.items.filter { !$0.isRead }.count
                self.initialUnreadPermission = permissionResult.payload.items.filter { !$0.isRead }.count
                self.initialUnreadLeave = leaveResult.payload.items.filter { !$0.isRead }.count
                self.initialUnreadOvertime = overtimeResult.payload.items.filter { !$0.isRead }.count
                self.initialUnreadAnnouncement = announcementResult.payload.items.filter { !$0.isRead }.count
                
                // Reset read counts
                self.readCountAll = 0
                self.readCountMyRequest = 0
                self.readCountPermission = 0
                self.readCountLeave = 0
                self.readCountOvertime = 0
                self.readCountAnnouncement = 0
                
                // Sync badge with actual notification count
                NotificationBadgeCounter.shared.setBadge(self.totalBadgeCount)
                
                // Update pagination state
                if let pagination = allResult.payload.pagination {
                    self.hasMoreAll = pagination.hasMore
                } else {
                    self.hasMoreAll = false
                }
                
                if let pagination = myRequestResult.payload.pagination {
                    self.hasMoreMyRequest = pagination.hasMore
                } else {
                    self.hasMoreMyRequest = false
                }
                
                if let pagination = permissionResult.payload.pagination {
                    self.hasMorePermission = pagination.hasMore
                } else {
                    self.hasMorePermission = false
                }
                
                if let pagination = leaveResult.payload.pagination{
                    self.hasMoreLeave = pagination.hasMore
                }else {
                    self.hasMoreLeave = false
                }
                
                if let pagination = overtimeResult.payload.pagination{
                    self.hasMoreOvertime = pagination.hasMore
                }else {
                    self.hasMoreOvertime = false
                }
                
                if let pagination = announcementResult.payload.pagination{
                    self.hasMoreAnnouncement = pagination.hasMore
                }else {
                    self.hasMoreAnnouncement = false
                }
                
                self.errorMessage = nil
                self.isLoading = false
            }
            
        } catch {
            print("[StaffNotificationViewModel] fetchAll error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            print("Error fetching notifications: \(error.localizedDescription)")
        }
    }
    
    // Load more notifications for "All" tab
    func loadMoreAll() async {
        guard hasMoreAll && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentAllPage + 1
        
        do {
            let response = try await NotificationService.shared.getAllStaffNotifications(page: nextPage)
            await MainActor.run {
                self.all.append(contentsOf: response.payload.items)
                self.currentAllPage = nextPage
                if let pagination = response.payload.pagination {
                    self.hasMoreAll = pagination.hasMore
                } else {
                    self.hasMoreAll = false
                }
                self.isLoadingMore = false
            }
        } catch {
            print("[StaffNotificationViewModel] loadMoreAll error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    // Load more notifications for "My Request" tab
    func loadMoreMyRequest() async {
        guard hasMoreMyRequest && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentMyRequestPage + 1
        
        do {
            let response = try await NotificationService.shared.getMyRequestStaffNotification(page: nextPage)
            print("[StaffNotificationViewModel] loadMoreMyRequest page \(nextPage) returned \(response.payload.items.count) items")
            await MainActor.run {
                self.myRequest.append(contentsOf: response.payload.items)
                self.currentMyRequestPage = nextPage
                if let pagination = response.payload.pagination {
                    self.hasMoreMyRequest = pagination.hasMore
                } else {
                    self.hasMoreMyRequest = false
                }
                self.isLoadingMore = false
            }
        } catch {
            print("[StaffNotificationViewModel] loadMoreMyRequest error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    // Load more permission
    func loadMorePermission() async {
        guard hasMorePermission && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentPermissionPage + 1
        
        do {
            let response = try await NotificationService.shared.getPermissionStaffNotification(page: nextPage)
            print("[StaffNotificationViewModel] loadMorePermission page \(nextPage) returned \(response.payload.items.count) items")
            await MainActor.run {
                self.permission.append(contentsOf: response.payload.items)
                self.currentPermissionPage = nextPage
                if let pagination = response.payload.pagination {
                    self.hasMorePermission = pagination.hasMore
                } else {
                    self.hasMorePermission = false
                }
                self.isLoadingMore = false
            }
        } catch {
            print("[StaffNotificationViewModel] loadMorePermission error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    // load more leave
    func loadMoreLeave() async {
        guard hasMoreLeave && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentLeavePage + 1
        
        do {
            let response = try await NotificationService.shared.getLeaveStaffNotification(page: nextPage)
            print("[StaffNotificationViewModel] loadMoreLeave page \(nextPage) returned \(response.payload.items.count) items")
            await MainActor.run {
                self.leave.append(contentsOf: response.payload.items)
                self.currentLeavePage = nextPage
                if let pagination = response.payload.pagination {
                    self.hasMoreLeave = pagination.hasMore
                } else {
                    self.hasMoreLeave = false
                }
                self.isLoadingMore = false
            }
        } catch {
            print("[StaffNotificationViewModel] loadMoreLeave error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    // load more overtime
    func loadMoreOvertime() async {
        guard hasMoreOvertime && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentOvertimePage + 1
        
        do {
            let response = try await NotificationService.shared.getOvertimeStaffNotification(page: nextPage)
            print("[StaffNotificationViewModel] loadMoreOvertime page \(nextPage) returned \(response.payload.items.count) items")
            await MainActor.run {
                self.overtime.append(contentsOf: response.payload.items)
                self.currentOvertimePage = nextPage
                if let pagination = response.payload.pagination {
                    self.hasMoreOvertime = pagination.hasMore
                } else {
                    self.hasMoreOvertime = false
                }
                self.isLoadingMore = false
            }
        } catch {
            print("[StaffNotificationViewModel] loadMoreOvertime error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    // load more announcement
    func loadMoreAnnouncement() async {
        guard hasMoreAnnouncement && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentAnnouncementPage + 1
        
        do {
            let response = try await NotificationService.shared.getAnnouncementStaffNotification(page: nextPage)
            print("[StaffNotificationViewModel] loadMoreAnnouncement page \(nextPage) returned \(response.payload.items.count) items")
            await MainActor.run {
                self.announcement.append(contentsOf: response.payload.items)
                self.currentAnnouncementPage = nextPage
                if let pagination = response.payload.pagination {
                    self.hasMoreAnnouncement = pagination.hasMore
                } else {
                    self.hasMoreAnnouncement = false
                }
                self.isLoadingMore = false
            }
        } catch {
            print("[StaffNotificationViewModel] loadMoreAnnouncement error: \(error)")
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    private enum NotificationCategory {
        case all, myRequest, permission, leave, overtime, announcement
    }
    
    // Helper function to mark a notification as read in an array
    private func markAsRead(in array: inout [StaffNotificationModel], notificationID: String, category: NotificationCategory) {
        if let index = array.firstIndex(where: { $0.notificationID == notificationID && !$0.isRead }) {
            let notification = array[index]
            // Create a new notification with isRead = true
            let updatedNotification = StaffNotificationModel(
                notificationID: notification.notificationID,
                sender: notification.sender,
                message: notification.message,
                notificationType: notification.notificationType,
                relatedEntityId: notification.relatedEntityId,
                isRead: true,
                createdAt: notification.createdAt,
                updatedAt: notification.updatedAt
            )
            array[index] = updatedNotification
            
            // Increment read count for badge calculation
            switch category {
            case .all:
                readCountAll += 1
            case .myRequest:
                readCountMyRequest += 1
            case .permission:
                readCountPermission += 1
            case .leave:
                readCountLeave += 1
            case .overtime:
                readCountOvertime += 1
            case .announcement:
                readCountAnnouncement += 1
            }
        }
    }
    
    // Get badge counts (uses initial count minus read count)
    var badgeCountAll: Int {
        max(0, initialUnreadAll - readCountAll)
    }
    
    var badgeCountMyRequest: Int {
        max(0, initialUnreadMyRequest - readCountMyRequest)
    }
    
    var badgeCountPermission: Int {
        max(0, initialUnreadPermission - readCountPermission)
    }
    
    var badgeCountLeave: Int {
        max(0, initialUnreadLeave - readCountLeave)
    }
    
    var badgeCountOvertime: Int {
        max(0, initialUnreadOvertime - readCountOvertime)
    }
    
    var badgeCountAnnouncement: Int {
        // Calculate based on actual current state of notifications
        announcement.filter { !$0.isRead }.count
    }
    
    // Total badge count across all tabs
    var totalBadgeCount: Int {
        badgeCountAll + badgeCountMyRequest + badgeCountPermission + badgeCountLeave + badgeCountOvertime + badgeCountAnnouncement
    }
    
    // update notification status
    func updateNotificationStatus(notificationID: String ) async {
        do {
            let reponse = try await NotificationService.shared.updateNotificationStatus(
                notificationID: notificationID)
            print("update notic reponse: ",reponse)
            
            // Update local state immediately
            await MainActor.run {
                // Check which category this notification belongs to and update accordingly
                if self.all.contains(where: { $0.notificationID == notificationID }) {
                    markAsRead(in: &self.all, notificationID: notificationID, category: .all)
                }
                if self.myRequest.contains(where: { $0.notificationID == notificationID }) {
                    markAsRead(in: &self.myRequest, notificationID: notificationID, category: .myRequest)
                }
                if self.permission.contains(where: { $0.notificationID == notificationID }) {
                    markAsRead(in: &self.permission, notificationID: notificationID, category: .permission)
                }
                if self.leave.contains(where: { $0.notificationID == notificationID }) {
                    markAsRead(in: &self.leave, notificationID: notificationID, category: .leave)
                }
                if self.overtime.contains(where: { $0.notificationID == notificationID }) {
                    markAsRead(in: &self.overtime, notificationID: notificationID, category: .overtime)
                }
                if self.announcement.contains(where: { $0.notificationID == notificationID }) {
                    markAsRead(in: &self.announcement, notificationID: notificationID, category: .announcement)
                }
                // Sync badge with actual notification count
                NotificationBadgeCounter.shared.setBadge(self.totalBadgeCount)
            }
        } catch {
            self.errorMessage = error.localizedDescription
            print("error updating notification status: ",error)
        }
    }
    
    func updateNotificationStatusAll() async {
        do {
            let reponse = try await NotificationService.shared.updateNotificationStatusAll()
            print("update notic reponse: ",reponse)
            
            // Mark all unread announcements individually since read-all endpoint might not include them
            let unreadAnnouncements = await MainActor.run {
                self.announcement.filter { !$0.isRead }
            }
            
            // Mark each unread announcement as read on the server
            for announcement in unreadAnnouncements {
                do {
                    _ = try await NotificationService.shared.updateNotificationStatus(notificationID: announcement.notificationID)
                } catch {
                    print("Error marking announcement \(announcement.notificationID) as read: \(error.localizedDescription)")
                }
            }
            
            // Mark all notifications as read in local state
            await MainActor.run {
                // Count how many were unread before marking all as read
                let unreadAllCount = self.all.filter { !$0.isRead }.count
                let unreadMyRequestCount = self.myRequest.filter { !$0.isRead }.count
                let unreadPermissionCount = self.permission.filter { !$0.isRead }.count
                let unreadLeaveCount = self.leave.filter { !$0.isRead }.count
                let unreadOvertimeCount = self.overtime.filter { !$0.isRead }.count
                let unreadAnnouncementCount = self.announcement.filter { !$0.isRead }.count
                
                self.all = self.all.map { notification in
                    StaffNotificationModel(
                        notificationID: notification.notificationID,
                        sender: notification.sender,
                        message: notification.message,
                        notificationType: notification.notificationType,
                        relatedEntityId: notification.relatedEntityId,
                        isRead: true,
                        createdAt: notification.createdAt,
                        updatedAt: notification.updatedAt
                    )
                }
                self.myRequest = self.myRequest.map { notification in
                    StaffNotificationModel(
                        notificationID: notification.notificationID,
                        sender: notification.sender,
                        message: notification.message,
                        notificationType: notification.notificationType,
                        relatedEntityId: notification.relatedEntityId,
                        isRead: true,
                        createdAt: notification.createdAt,
                        updatedAt: notification.updatedAt
                    )
                }
                self.permission = self.permission.map { notification in
                    StaffNotificationModel(
                        notificationID: notification.notificationID,
                        sender: notification.sender,
                        message: notification.message,
                        notificationType: notification.notificationType,
                        relatedEntityId: notification.relatedEntityId,
                        isRead: true,
                        createdAt: notification.createdAt,
                        updatedAt: notification.updatedAt
                    )
                }
                self.leave = self.leave.map { notification in
                    StaffNotificationModel(
                        notificationID: notification.notificationID,
                        sender: notification.sender,
                        message: notification.message,
                        notificationType: notification.notificationType,
                        relatedEntityId: notification.relatedEntityId,
                        isRead: true,
                        createdAt: notification.createdAt,
                        updatedAt: notification.updatedAt
                    )
                }
                self.overtime = self.overtime.map { notification in
                    StaffNotificationModel(
                        notificationID: notification.notificationID,
                        sender: notification.sender,
                        message: notification.message,
                        notificationType: notification.notificationType,
                        relatedEntityId: notification.relatedEntityId,
                        isRead: true,
                        createdAt: notification.createdAt,
                        updatedAt: notification.updatedAt
                    )
                }
                self.announcement = self.announcement.map { notification in
                    StaffNotificationModel(
                        notificationID: notification.notificationID,
                        sender: notification.sender,
                        message: notification.message,
                        notificationType: notification.notificationType,
                        relatedEntityId: notification.relatedEntityId,
                        isRead: true,
                        createdAt: notification.createdAt,
                        updatedAt: notification.updatedAt
                    )
                }
                
                // Update read counts
                self.readCountAll += unreadAllCount
                self.readCountMyRequest += unreadMyRequestCount
                self.readCountPermission += unreadPermissionCount
                self.readCountLeave += unreadLeaveCount
                self.readCountOvertime += unreadOvertimeCount
                self.readCountAnnouncement += unreadAnnouncementCount
                
                // Sync badge with actual notification count
                NotificationBadgeCounter.shared.setBadge(self.totalBadgeCount)
            }
        } catch {
            self.errorMessage = error.localizedDescription
            print(error)
        }
    }
}
