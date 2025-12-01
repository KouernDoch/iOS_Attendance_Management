//
//  OvertimeNotificationRepository.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import Foundation

/// Repository for handling overtime notification detail API operations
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
    
    /// Fetch staff overtime notification detail
    /// Tries staff endpoint first, then student endpoint as fallback
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> (staffDetail: NotificationStaffOvertimeDetailPayload?, studentDetail: NotificationOvertimeDetailPayload?) {
        // Try staff endpoint first
        do {
            print("🔵 Trying staff endpoint for notificationID: \(notificationID)")
            let response = try await overtimeNotificationDetailService.getStaffOvertimeNotificationDetail(notificationID: notificationID)
            print("✅ Staff endpoint succeeded")
            return (response.payload, nil)
        } catch let staffError {
            // Try student endpoint as fallback
            print("⚠️ Staff endpoint failed: \(staffError.localizedDescription), trying student endpoint as fallback")
            do {
                print("🔵 Trying student endpoint for notificationID: \(notificationID)")
                let response = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(notificationID: notificationID)
                print("✅ Student endpoint succeeded as fallback")
                return (nil, response.payload)
            } catch let studentError {
                print("❌ Both endpoints failed. Staff error: \(staffError.localizedDescription), Student error: \(studentError.localizedDescription)")
                // Throw the original staff error since that was the primary attempt
                throw staffError
            }
        }
    }
    
    /// Fetch student overtime notification detail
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
    
    /// Fetch admin overtime notification detail
    /// First gets admin notification, then fetches the related overtime detail
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> (staffDetail: NotificationStaffOvertimeDetailPayload?, studentDetail: NotificationOvertimeDetailPayload?) {
        // First, get the admin notification to get the related entity ID
        let notificationResponse = try await adminNotificationDetailService.getAdminOvertimeNotificationDetail(notificationID: notificationID)
        let relatedEntityId = notificationResponse.payload.relatedEntityId
        
        // Try staff endpoint first
        do {
            let overtimeResponse = try await overtimeNotificationDetailService.getStaffOvertimeNotificationDetail(notificationID: relatedEntityId)
            return (overtimeResponse.payload, nil)
        } catch {
            // If staff endpoint fails, try student endpoint
            print("Staff endpoint failed, trying student endpoint: \(error.localizedDescription)")
            do {
                let response = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(notificationID: relatedEntityId)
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

