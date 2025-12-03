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
        // Step 1: Get the admin notification metadata to extract relatedEntityId
        let notificationResponse = try await adminNotificationDetailService.getAdminOvertimeNotificationDetail(notificationID: notificationID)
        guard let relatedEntityId = notificationResponse.payload.relatedEntityId, !relatedEntityId.isEmpty else {
            throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Admin notification does not have a relatedEntityId"])
        }
        
        // Step 2: Use the relatedEntityId to fetch the actual overtime detail
        // Try staff endpoint first (standby instructor)
        do {
            let staffResponse = try await overtimeNotificationDetailService.getStaffOvertimeNotificationDetail(notificationID: relatedEntityId)
            if let payload = staffResponse.payload {
                return (payload, nil)
            }
            // If payload is nil, try student format
            print("Admin overtime detail staff payload is nil, trying student format")
        } catch let staffError as NetworkError {
            // If it's a decoding error or 404, try student format
            if case .decodingError = staffError {
                print("Admin overtime detail is not staff format (decoding error), trying student format")
            } else if case .custom(let message) = staffError, message.lowercased().contains("not found") {
                print("Admin overtime detail not found in staff endpoint, trying student format")
            } else {
                // For other network errors, try student format anyway
                print("Admin overtime detail staff endpoint failed, trying student format: \(staffError.localizedDescription)")
            }
        } catch {
            // Check if it's a decoding-related error or not found
            let errorDescription = error.localizedDescription.lowercased()
            if errorDescription.contains("decod") || errorDescription.contains("decode") || errorDescription.contains("not found") {
                print("Admin overtime detail staff format failed, trying student format: \(error.localizedDescription)")
            } else {
                // For other errors, still try student format as fallback
                print("Admin overtime detail staff endpoint error, trying student format: \(error.localizedDescription)")
            }
        }
        
        // Step 3: Try parsing as student overtime detail
        do {
            let studentResponse = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(notificationID: relatedEntityId)
            guard let payload = studentResponse.payload else {
                throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Overtime detail payload is nil for both staff and student formats"])
            }
            return (nil, payload)
        } catch {
            // If student format also fails, throw with a helpful message
            throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to fetch overtime detail using relatedEntityId '\(relatedEntityId)'. Both staff and student endpoints failed: \(error.localizedDescription)"])
        }
    }
}

