//
//  NotificationPermissionDetailViewModel.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import SwiftUI

class NotificationPermissionDetailViewModel: ObservableObject {
    @Published var permissionDetail: PermissionDetailNotification?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private let service = NotificationService.shared
    
    func getPermissionNotificationDetail(notificationID: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let response = try await service.getPermissionNotificationDetail(notificationID: notificationID)
            await MainActor.run {
                self.permissionDetail = response.payload
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                print("❌ Error fetching permission notification detail: \(error)")
            }
        }
    }
}

