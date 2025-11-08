import SwiftUI

class StudentNotificationViewModel: ObservableObject {
    
    @Published var all: [StudentNotificationModel] = []
    @Published var myRequest: [StudentNotificationModel] = []
    @Published var permission: [StudentNotificationModel] = []
    @Published var leave: [StudentNotificationModel] = []
    @Published var overtime: [StudentNotificationModel] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    
    func fetchAll() async {
        // Only set loading if not already loading to avoid unnecessary updates
        if !isLoading {
            await MainActor.run {
                self.isLoading = true
            }
        }
        
        async let all = fetchAllStudentNotification()
        async let myRequest = fetchMyRequestStudentNotification()
        async let permission = fetchPermissionStudentNotification()
        async let leave = fetchLeaveStudentNotification()
        async let overtime = fetchOvertimeStudentNotification()
        
        do {
            let results = try await (
                all,
                myRequest,
                permission,
                leave,
                overtime
            )
            await MainActor.run {
                self.all = results.0
                self.myRequest = results.1
                self.permission = results.2
                self.leave = results.3
                self.overtime = results.4
                self.errorMessage = nil
                self.isLoading = false
            }
 
            print(results.0)
            print(results.1)
            
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            print("error fetching data notification:",errorMessage ?? "nothing error")
        }
    }

    func fetchAllStudentNotification() async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getAllStudentNotifications()
    }
    
    func fetchMyRequestStudentNotification() async throws -> [StudentNotificationModel] {
        try await NotificationService.shared.getMyRequestStudentNotification()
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
