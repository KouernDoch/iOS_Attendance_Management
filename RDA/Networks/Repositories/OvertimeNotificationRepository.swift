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
    
    func getStudentOvertimeNotificationDetail(notificationID: String, standbyInstructorId: String? = nil, studentUserId: String? = nil) async throws -> NotificationOvertimeDetailPayload {
        guard !notificationID.isEmpty else {
            throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid notification ID"])
        }
        
        var studentPayload: NotificationOvertimeDetailPayload?
        var studentError: Error?
        
        // First, try the student endpoint
        do {
            let response = try await overtimeNotificationDetailService.getStudentOvertimeNotificationDetail(notificationID: notificationID)
            if let payload = response.payload {
                studentPayload = payload
                // If we have adminResponseDTO, return it immediately
                if payload.adminResponseDTO?.responseDialog != nil && !(payload.adminResponseDTO?.responseDialog?.isEmpty ?? true) {
                    return payload
                }
            }
        } catch {
            studentError = error
            print("Student endpoint failed: \(error.localizedDescription)")
        }
        
        // Try standby instructor endpoint to get the rejection reason
        // Use provided standbyInstructorId, or try notificationID as standby instructor ID
        let standbyId = standbyInstructorId ?? notificationID
        do {
            if let staffPayload = try await getStudentOvertimeFromStandbyInstructor(
                standbyInstructorId: standbyId,
                studentUserId: studentUserId,
                originalNotificationID: notificationID
            ) {
                // If we have an existing student payload, merge the adminResponseDTO into it
                if let existingPayload = studentPayload, let adminResponse = staffPayload.adminResponseDTO {
                    return NotificationOvertimeDetailPayload(
                        overtimeID: existingPayload.overtimeID,
                        requestTime: existingPayload.requestTime,
                        startedTime: existingPayload.startedTime,
                        endedTime: existingPayload.endedTime,
                        objective: existingPayload.objective,
                        duration: existingPayload.duration,
                        status: existingPayload.status,
                        isWeekDay: existingPayload.isWeekDay,
                        currentUser: existingPayload.currentUser,
                        adminResponseDTO: adminResponse,
                        instructorStandbys: existingPayload.instructorStandbys,
                        className: existingPayload.className,
                        createdAt: existingPayload.createdAt,
                        updatedAt: existingPayload.updatedAt
                    )
                }
                // Otherwise, use the payload from standby instructor (it has adminResponseDTO)
                return staffPayload
            }
        } catch {
            print("Standby instructor endpoint failed: \(error.localizedDescription)")
        }
        
        // If we have a student payload (even without adminResponseDTO), return it
        if let payload = studentPayload {
            return payload
        }
        
        // If both failed, throw the student error
        if let error = studentError {
            throw error
        }
        
        throw NSError(domain: "OvertimeNotificationRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Overtime detail payload is nil"])
    }
    
    // Helper method to extract student overtime from standby instructor response
    private func getStudentOvertimeFromStandbyInstructor(standbyInstructorId: String, studentUserId: String?, originalNotificationID: String? = nil) async throws -> NotificationOvertimeDetailPayload? {
        let staffResponse = try await overtimeNotificationDetailService.getStaffOvertimeNotificationDetail(notificationID: standbyInstructorId)
        
        guard let staffPayload = staffResponse.payload else {
            return nil
        }
        
        // Find the student's overtime in the studentsWithOvertime array
        // Priority: 1) Match by overtimeId if originalNotificationID is provided, 2) Match by userId, 3) Take first one
        var studentOvertime: NotificationStudentOvertime?
        if let originalID = originalNotificationID {
            // Try to match by overtimeId first
            studentOvertime = staffPayload.studentsWithOvertime.first { overtime in
                overtime.overtimeId == originalID
            }
        }
        
        // If not found by overtimeId, try by userId
        if studentOvertime == nil, let userId = studentUserId {
            studentOvertime = staffPayload.studentsWithOvertime.first { overtime in
                overtime.currentUser?.userID == userId
            }
        }
        
        // If still not found, take the first one
        let finalStudentOvertime = studentOvertime ?? staffPayload.studentsWithOvertime.first
        
        guard let studentOT = finalStudentOvertime else {
            return nil
        }
        
        // Convert NotificationStudentOvertime to NotificationOvertimeDetailPayload
        // Use adminResponseDTO from staffPayload (standby instructor level rejection)
        return NotificationOvertimeDetailPayload(
            overtimeID: studentOT.overtimeId,
            requestTime: studentOT.requestTime,
            startedTime: studentOT.startedTime,
            endedTime: studentOT.endedTime,
            objective: studentOT.objective,
            duration: studentOT.duration,
            status: studentOT.status,
            isWeekDay: studentOT.isWeekday,
            currentUser: studentOT.currentUser,
            adminResponseDTO: staffPayload.adminResponseDTO, // Use the admin response from standby instructor
            instructorStandbys: [], // Can be populated if needed
            className: studentOT.currentUser?.className ?? "",
            createdAt: studentOT.createdAt ?? "",
            updatedAt: studentOT.updatedAt ?? ""
        )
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

