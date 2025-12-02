//
//  OvertimeNotificationRepository.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import Foundation

class OvertimeNotificationRepository {
    static let shared = OvertimeNotificationRepository()
    private let overtimeNotificationDetailService: OvertimeNotificationDetailProtocol
    private let adminNotificationDetailService: AdminNotificationDetailProtocol
    
    init(
        overtimeNotificationDetailService: OvertimeNotificationDetailProtocol = OvertimeNotificationDetailService.shared,
        adminNotificationDetailService: AdminNotificationDetailProtocol = OvertimeNotificationDetailService.shared
    ) {
        self.overtimeNotificationDetailService = overtimeNotificationDetailService
        self.adminNotificationDetailService = adminNotificationDetailService
    }
    
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> (staffDetail: NotificationStaffOvertimeDetailPayload?, studentDetail: NotificationOvertimeDetailPayload?) {
        // Try staff endpoint first
        do {
            let response = try await overtimeNotificationDetailService.getStaffOvertimeNotificationDetail(notificationID: notificationID)
            return (response.payload, nil)
        } catch let staffError {
            // Try student endpoint as fallback
            do {
                let response = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(notificationID: notificationID)
                return (nil, response.payload)
            } catch _ {
                // Throw the original staff error since that was the primary attempt
                throw staffError
            }
        }
    }
    
    func getStudentOvertimeNotificationDetail(notificationID: String) async throws -> NotificationOvertimeDetailPayload {
        guard !notificationID.isEmpty else {
            throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid notification ID"])
        }
        
        let response = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(notificationID: notificationID)
        
        guard let payload = response.payload else {
            throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Overtime detail payload is nil"])
        }
        
        return payload
    }
    
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> (staffDetail: NotificationStaffOvertimeDetailPayload?, studentDetail: NotificationOvertimeDetailPayload?) {
        // First, get the admin notification to get the related entity ID
        let notificationResponse = try await adminNotificationDetailService.getAdminOvertimeNotificationDetail(notificationID: notificationID)
        let relatedEntityId = notificationResponse.payload.relatedEntityId
        
        // Try staff endpoint first
        do {
            let overtimeResponse = try await overtimeNotificationDetailService.getStaffOvertimeNotificationDetail(
                notificationID: relatedEntityId ?? ""
            )
            return (overtimeResponse.payload, nil)
        } catch {
            // If staff endpoint fails, try student endpoint
            print("Staff endpoint failed, trying student endpoint: \(error.localizedDescription)")
            do {
                let response = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(
                    notificationID: relatedEntityId ?? ""
                )
                guard let payload = response.payload else {
                    throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Overtime detail payload is nil"])
                }
                return (nil, payload)
            } catch {
                throw error
            }
        }
    }
}

