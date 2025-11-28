//
//  NotificationOvertimeDetailViewModel.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import SwiftUI

class NotificationOvertimeDetailViewModel: ObservableObject {
    @Published var staffOvertimeDetail: StaffOvertimeDetailPayload?
    @Published var studentOvertimeDetail: OvertimeDetailPayload?
    @Published var adminOvertimeDetail: AdminOTItemPayload?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private let service = NotificationService.shared
    
    func getStaffOvertimeNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let response = try await service.getStaffOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.staffOvertimeDetail = response.payload
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error fetching staff overtime notification detail: \(error)")
            }
        }
    }
    
    func getStudentOvertimeNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let response = try await service.getStudentOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.studentOvertimeDetail = response.payload
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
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
            let response = try await service.getAdminOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.adminOvertimeDetail = response.payload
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

