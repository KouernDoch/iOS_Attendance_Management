import SwiftUI

class AdminNotificationViewModel: ObservableObject {
    
    @Published var all: [AdminNotificationModel] = []
    @Published var permission: [AdminNotificationModel] = []
    @Published var leave: [AdminNotificationModel] = []
    @Published var overtime: [AdminNotificationModel] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    
    // Pagination state
    @Published var currentAllPage = 1
    @Published var currentPermissionPage = 1
    @Published var currentLeavePage = 1
    @Published var currentOvertimePage = 1
    @Published var hasMoreAll: Bool = true
    @Published var hasMorePermission: Bool = true
    @Published var hasMoreLeave: Bool = true
    @Published var hasMoreOvertime: Bool = true
    
    func fetchAll() async {
        
        if !isLoading {
            await MainActor.run {
                self.isLoading = true
            }
        }
        
        async let allResponse = NotificationService.shared.getAllAdminNotifications(
            page: 1
        )
        async let permissionResponse = NotificationService.shared.getPermissionAdminNotification(
            page: 1
        )
        async let leaveResponse = NotificationService.shared.getLeaveAdminNotification(
            page: 1
        )
        async let overtimeResponse = NotificationService.shared.getOvertimeAdminNotification(
            page: 1
        )
        
        do {
            let allResult = try await allResponse
            let permissionResult = try await permissionResponse
            let leaveResult = try await leaveResponse
            let overtimeResult = try await overtimeResponse
            
            await MainActor.run {
                self.all = allResult.payload.items
                self.permission = permissionResult.payload.items
                self.leave = leaveResult.payload.items
                self.overtime = overtimeResult.payload.items
                self.currentAllPage = 1
                self.currentPermissionPage = 1
                self.currentLeavePage = 1
                self.currentOvertimePage = 1
                
                // Update pagination state
                if let pagination = allResult.payload.pagination {
                    self.hasMoreAll = pagination.hasMore
                } else {
                    self.hasMoreAll = false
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
                
                self.errorMessage = nil
                self.isLoading = false
            }
            
        } catch {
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
            let response = try await NotificationService.shared.getAllAdminNotifications(
                page: nextPage
            )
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
            let response = try await NotificationService.shared.getPermissionAdminNotification(
                page: nextPage
            )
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
            let response = try await NotificationService.shared.getLeaveAdminNotification(
                page: nextPage
            )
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
            let response = try await NotificationService.shared.getOvertimeAdminNotification(
                page: nextPage
            )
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
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more notifications: \(error.localizedDescription)")
        }
    }
    
    // update notification status
    func updateNotificationStatus(notificationID: String ) async {
        do {
            let reponse = try await NotificationService.shared.updateNotificationStatus(
                notificationID: notificationID)
            print("update notic reponse: ",reponse)
        } catch {
            self.errorMessage = error.localizedDescription
            print("error updating notification status: ",error)
        }
    }
    
    func updateNotificationStatusAll() async {
        do {
            let reponse = try await NotificationService.shared.updateNotificationStatusAll()
            print("update notic reponse: ",reponse)
        } catch {
            self.errorMessage = error.localizedDescription
            print(error)
        }
    }
}
