import SwiftUI

class NotificationOvertimeDetailViewModel: ObservableObject {
    @Published var staffOvertimeDetail: NotificationStaffOvertimeDetailPayload?
    @Published var studentOvertimeDetail: NotificationOvertimeDetailPayload?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private let repository: OvertimeNotificationRepository
    
    init(repository: OvertimeNotificationRepository = OvertimeNotificationRepository.shared) {
        self.repository = repository
    }
    
    func getStaffOvertimeNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            print("getStaffOvertimeNotificationDetail with ID: \(notificationID)")
            let result = try await repository.getStaffOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.staffOvertimeDetail = result.staffDetail
                self.studentOvertimeDetail = result.studentDetail
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error fetching staff overtime notification detail: \(error.localizedDescription)")
            }
        }
    }
    
    func getStudentOvertimeNotificationDetail(notificationID: String, standbyInstructorId: String? = nil, studentUserId: String? = nil) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let payload = try await repository.getStudentOvertimeNotificationDetail(
                notificationID: notificationID,
                standbyInstructorId: standbyInstructorId,
                studentUserId: studentUserId
            )
            await MainActor.run {
                self.studentOvertimeDetail = payload
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                // Only clear data if we get an error and don't have existing data
                if self.studentOvertimeDetail == nil {
                    self.errorMessage = error.localizedDescription
                }
                self.isLoading = false
                print("Error fetching student overtime notification detail: \(error)")
            }
        }
    }
    
    func getAdminOvertimeNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let result = try await repository.getAdminOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.staffOvertimeDetail = result.staffDetail
                self.studentOvertimeDetail = result.studentDetail
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error fetching admin overtime notification detail: \(error)")
            }
        }
    }
}

