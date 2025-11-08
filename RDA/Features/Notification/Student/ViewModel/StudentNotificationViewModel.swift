import SwiftUI

class StudentNotificationViewModel: ObservableObject {
    
    @Published var studentNotificationData: [StudentNotificationModel] = []
    @Published var studentErrorMessage: String?

    func fetchStudentNotification() async {
        do {
            let studentNotifications = try await NotificationService.shared.getAllStudentNotifications()
            await MainActor.run {
                self.studentNotificationData = studentNotifications
                self.studentErrorMessage = nil
            }
            print("========= Notification for student ==========")
            print(studentNotificationData[0])
            print("========================")
        } catch {
            self.studentErrorMessage = "fetching student notification error: \(error.localizedDescription)"
        }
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
