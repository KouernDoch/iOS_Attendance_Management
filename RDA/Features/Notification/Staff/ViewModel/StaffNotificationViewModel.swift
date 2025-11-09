import SwiftUI

class StaffNotificationViewModel: ObservableObject {
    
    @Published var stafftNotificationData: [StaffNotificationModel] = []
    @Published var staffErrorMessage: String?
    
    func fetchStaffNotification() async {
        do {
            let staffNotifications = try await NotificationService.shared.getAllStaffNotifications(
                page: 1
            )
            await MainActor.run {
                self.stafftNotificationData = staffNotifications
                self.staffErrorMessage = nil
            }
            print("========= Notification for staff ==========")
            print(staffNotifications)
            print("========================")
        }catch {
            self.staffErrorMessage = "fetch staff notification error: \(error.localizedDescription)"
        }
    }
    
    // mock notification data
    @Published var notificationsMockData: [StaffNotificationModelMock] = [
        StaffNotificationModelMock(
               description: "Dear teacher Sok Polen and teacher Von Tavan, my name is Alice Johnson from Class A1. I would like to ask for permission to be absent this afternoon as I have a medical appointment. Thank you for your understanding.",
               userName: "Alice Johnson",
               userProfile: "https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg",
               timeStemp: "2",
               isRead: false
           ),
        StaffNotificationModelMock(
               description: "Good afternoon teacher, this is Brian Lee from BTB class. I just wanted to inform you that I will be a bit late for class today due to heavy rain in my area. I apologize for the inconvenience and appreciate your patience.",
               userName: "Brian Lee",
               userProfile: "https://images.pexels.com/photos/614810/pexels-photo-614810.jpeg",
               timeStemp: "5",
               isRead: true
           ),
        StaffNotificationModelMock(
               description: "Dear teacher, I am Sophia Kim from the morning shift. I am currently not feeling well and would like to request permission to rest today. I will make sure to catch up with all the lessons I missed. Thank you for your kind understanding.",
               userName: "Sophia Kim",
               userProfile: "https://images.pexels.com/photos/1704488/pexels-photo-1704488.jpeg",
               timeStemp: "8",
               isRead: true
           ),
        StaffNotificationModelMock(
               description: "Hello teacher, this is Daniel Park from Class B. I would like to inform you that our group has completed the project early and submitted it via Google Classroom. Please kindly check it when you have time. Thank you so much.",
               userName: "Daniel Park",
               userProfile: "https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg",
               timeStemp: "12",
               isRead: true
           ),
        StaffNotificationModelMock(
               description: "Dear teacher, my name is Emma Stone from Class BTB. I will not be able to attend the extra session tomorrow morning due to a family emergency. I apologize for the short notice and truly appreciate your understanding.",
               userName: "Emma Stone",
               userProfile: "https://images.pexels.com/photos/2379004/pexels-photo-2379004.jpeg",
               timeStemp: "20",
               isRead: false
           )
       ]
    
    var unreadNotifications: [StaffNotificationModelMock] {
        notificationsMockData.filter { $0.isRead }
    }
        
    var unreadCount: Int {
        unreadNotifications.count
    }

    
}
