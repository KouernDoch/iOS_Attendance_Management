import Foundation

protocol NotificationServiceProtocol{
    func getAllStudentNotifications() async throws -> [StudentNotificationModel]
    func getAllStaffNotifications() async throws -> [StaffNotificationModelMock]
}

