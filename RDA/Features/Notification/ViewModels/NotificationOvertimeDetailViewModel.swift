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
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    func getStaffOvertimeNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        // Try staff endpoint first
        do {
            let response = try await NotificationService.shared.getStudentOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.studentOvertimeDetail = response.payload
                self.isLoading = false
            }
        } catch {
            //try student endpoint
            print("Staff endpoint failed, trying student endpoint: \(error.localizedDescription)")
            do {
                let response = try await NotificationService.shared.getStaffOvertimeNotificationDetail(notificationID: notificationID)
                await MainActor.run {
                    self.staffOvertimeDetail = response.payload
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    print("Error fetching overtime notification detail: \(error)")
                }
            }
        }
    }
    
    func getStudentOvertimeNotificationDetail(notificationID: String) async {
        // Validate ID is not empty
        guard !notificationID.isEmpty else {
            await MainActor.run {
                errorMessage = "Invalid notification ID"
                isLoading = false
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let response = try await NotificationService.shared.getStudentOvertimeNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.studentOvertimeDetail = response.payload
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
            let notificationResponse = try await NotificationService.shared.getAdminOvertimeNotificationDetail(notificationID: notificationID)
            let relatedEntityId = notificationResponse.payload.relatedEntityId
            
            // Try staff endpoint first
            do {
                let overtimeResponse = try await NotificationService.shared.getStaffOvertimeNotificationDetail(notificationID: relatedEntityId)
                await MainActor.run {
                    self.staffOvertimeDetail = overtimeResponse.payload
                    self.isLoading = false
                }
            } catch {
                // If staff endpoint fails, try student endpoint
                print("Staff endpoint failed, trying student endpoint: \(error.localizedDescription)")
                do {
                    let response = try await NotificationService.shared.getStudentOvertimeNotificationDetail(notificationID: relatedEntityId)
                    await MainActor.run {
                        self.studentOvertimeDetail = response.payload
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
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("Error fetching admin notification: \(error)")
            }
        }
    }
}

