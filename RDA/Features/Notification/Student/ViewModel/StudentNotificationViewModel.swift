import SwiftUI

class StudentNotificationViewModel: ObservableObject {
    
    @Published var all: [StudentNotificationModel] = []
    @Published var myRequest: [StudentNotificationModel] = []
    @Published var permission: [StudentNotificationModel] = []
    @Published var leave: [StudentNotificationModel] = []
    @Published var overtime: [StudentNotificationModel] = []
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
    
    func fetchAll() async {
        
        if !isLoading {
            await MainActor.run {
                self.isLoading = true
            }
        }
        
        async let allResponse = NotificationService.shared.getAllStudentNotifications(page: 1)
        async let myRequestResponse = NotificationService.shared.getMyRequestStudentNotification(page: 1)
        async let permissionResponse = NotificationService.shared.getPermissionStudentNotification()
        async let leaveResponse = NotificationService.shared.getLeaveStudentNotification()
        async let overtimeResponse = NotificationService.shared.getOvertimeStudentNotification()
        
        do {
            let allResponseResult = try await allResponse
            let myRequestResponseResult = try await myRequestResponse
            let permissionResult = try await permissionResponse
            let leaveResult = try await leaveResponse
            let overtimeResult = try await overtimeResponse
            
            await MainActor.run {
                self.all = allResponseResult.payload.items
                self.myRequest = myRequestResponseResult.payload.items
                self.permission = permissionResult.payload.items
                self.leave = leaveResult.payload.items
                self.overtime = overtimeResult.payload.items
                self.currentAllPage = 1
                self.currentMyRequestPage = 1
                
                // Update pagination state
                if let pagination = allResponseResult.payload.pagination {
                    self.hasMoreAll = pagination.hasMore
                } else {
                    self.hasMoreAll = false
                }
                
                if let pagination = myRequestResponseResult.payload.pagination {
                    self.hasMoreMyRequest = pagination.hasMore
                } else {
                    self.hasMoreMyRequest = false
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
            let response = try await NotificationService.shared.getAllStudentNotifications(page: nextPage)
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
            print("Error loading more all notifications: \(error.localizedDescription)")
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
            let response = try await NotificationService.shared.getMyRequestStudentNotification(page: nextPage)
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
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoadingMore = false
            }
            print("Error loading more my request notifications: \(error.localizedDescription)")
        }
    }
}
