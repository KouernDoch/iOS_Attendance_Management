//
//  NotificationLeaveDetailViewModel.swift
//  RDA
//
//  Created by MacBook on 11/29/25.
//

import SwiftUI

class NotificationLeaveDetailViewModel: ObservableObject {
    @Published var leaveDetail: LeaveDetailNotification?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private let service = NotificationService.shared
    private let adminNotificationDetailService: AdminNotificationDetailProtocol = OvertimeNotificationDetailService.shared
    
    func getLeaveNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let response = try await service.getLeaveNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.leaveDetail = response.payload
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error fetching leave notification detail: \(error)")
            }
        }
    }
    
    func getAdminLeaveNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            do {
                let response = try await service.getLeaveNotificationDetail(notificationID: notificationID)
                await MainActor.run {
                    self.leaveDetail = response.payload
                    self.isLoading = false
                }
            } catch {
                let notificationResponse = try await adminNotificationDetailService.getAdminOvertimeNotificationDetail(notificationID: notificationID)
                let relatedEntityId = notificationResponse.payload.relatedEntityId ?? ""
                
                let response = try await service.getLeaveNotificationDetail(notificationID: relatedEntityId)
                await MainActor.run {
                    self.leaveDetail = response.payload
                    self.isLoading = false
                }
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error fetching admin leave notification detail: \(error)")
            }
        }
    }
}

