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
    @Published var hasMoreAll: Bool = true
    @Published var hasMoreMyRequest: Bool = true
    
    func fetchAll() async {
        
        if !isLoading {
            await MainActor.run {
                self.isLoading = true
            }
        }
        
        async let allResponse = NotificationService.shared.getAllStudentNotificationsWithPagination(page: 1)
        async let myRequestResponse = NotificationService.shared.getMyRequestStudentNotificationWithPagination(page: 1)
        async let permission = fetchPermissionStudentNotification()
        async let leave = fetchLeaveStudentNotification()
        async let overtime = fetchOvertimeStudentNotification()
        
        do {
            let allResponseResult = try await allResponse
            let myRequestResponseResult = try await myRequestResponse
            let results = try await (
                permission,
                leave,
                overtime
            )
            await MainActor.run {
                self.all = allResponseResult.payload.items
                self.myRequest = myRequestResponseResult.payload.items
                self.permission = results.0
                self.leave = results.1
                self.overtime = results.2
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
 
            print("All notifications count:", allResponseResult.payload.items.count)
            
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            print("error fetching data notification:",errorMessage ?? "nothing error")
        }
    }

    func fetchAllStudentNotification(page: Int) async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getAllStudentNotifications(page: page)
    }
    
    func fetchMyRequestStudentNotification(page: Int) async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getMyRequestStudentNotification(page: page)
    }
    
    // Load more notifications for "All" tab
    func loadMoreAll() async {
        guard hasMoreAll && !isLoadingMore else { return }
        
        await MainActor.run {
            self.isLoadingMore = true
        }
        
        let nextPage = currentAllPage + 1
        
        do {
            let response = try await NotificationService.shared.getAllStudentNotificationsWithPagination(page: nextPage)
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
            print("error loading more all notifications:", error.localizedDescription)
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
            let response = try await NotificationService.shared.getMyRequestStudentNotificationWithPagination(page: nextPage)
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
            print("error loading more my request notifications:", error.localizedDescription)
        }
    }
    
    
    func fetchPermissionStudentNotification() async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getPermissionStudentNotification()
    }
    
    func fetchLeaveStudentNotification() async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getLeaveStudentNotification()
    }
    
    func fetchOvertimeStudentNotification() async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getOvertimeStudentNotification()
    }
    
    // mock notification data
    @Published var notificationsMockData: [StudentNotificationModelMock] = [
        StudentNotificationModelMock(
               description: "Dear teacher Sok Polen and teacher Von Tavan, my name is Alice Johnson from Class A1. I would like to ask for permission to be absent this afternoon as I have a medical appointment. Thank you for your understanding.",
               userName: "Alice Johnson",
               userProfile: "https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg",
               timeStemp: "2",
               isRead: false
           ),
        StudentNotificationModelMock(
               description: "Good afternoon teacher, this is Brian Lee from BTB class. I just wanted to inform you that I will be a bit late for class today due to heavy rain in my area. I apologize for the inconvenience and appreciate your patience.",
               userName: "Brian Lee",
               userProfile: "https://images.pexels.com/photos/614810/pexels-photo-614810.jpeg",
               timeStemp: "5",
               isRead: true
           ),
        StudentNotificationModelMock(
               description: "Dear teacher, I am Sophia Kim from the morning shift. I am currently not feeling well and would like to request permission to rest today. I will make sure to catch up with all the lessons I missed. Thank you for your kind understanding.",
               userName: "Sophia Kim",
               userProfile: "https://images.pexels.com/photos/1704488/pexels-photo-1704488.jpeg",
               timeStemp: "8",
               isRead: true
           ),
        StudentNotificationModelMock(
               description: "Hello teacher, this is Daniel Park from Class B. I would like to inform you that our group has completed the project early and submitted it via Google Classroom. Please kindly check it when you have time. Thank you so much.",
               userName: "Daniel Park",
               userProfile: "https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg",
               timeStemp: "12",
               isRead: true
           )
       ]
    
    var unreadNotifications: [StudentNotificationModelMock] {
        notificationsMockData.filter { !$0.isRead }
    }
        
    var unreadCount: Int {
        unreadNotifications.count
    }
    
}
