import SwiftUI

class StaffNotificationViewModel: ObservableObject {
    
    @Published var all: [StaffNotificationModel] = []
    @Published var myRequest: [StaffNotificationModel] = []
    @Published var permission: [StaffNotificationModel] = []
    @Published var leave: [StaffNotificationModel] = []
    @Published var overtime: [StaffNotificationModel] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    
    // Pagination state
    @Published var currentAllPage = 1
    @Published var currentMyRequestPage = 1
    @Published var currentPermissionPage = 1
    @Published var currentLeavePage = 1
    @Published var currentOvertimePage = 1
    @Published var hasMoreAll: Bool = true
    @Published var hasMoreMyRequest: Bool = true
    @Published var hasMorePermission: Bool = true
    @Published var hasMoreLeave: Bool = true
    @Published var hasMoreOvertime: Bool = true
    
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
        
        do {
            let allResult = try await allResponse
            let myRequestResult = try await myRequestResponse
            let permissionResult = try await permissionResponse
            let leaveResult = try await leaveResponse
            let overtimeResult = try await overtimeResponse
            
            await MainActor.run {
                self.all = allResult.payload.items
                self.myRequest = myRequestResult.payload.items
                self.permission = permissionResult.payload.items
                self.leave = leaveResult.payload.items
                self.overtime = overtimeResult.payload.items
                self.currentAllPage = 1
                self.currentMyRequestPage = 1
                self.currentPermissionPage = 1
                self.currentLeavePage = 1
                self.currentOvertimePage = 1
                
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
