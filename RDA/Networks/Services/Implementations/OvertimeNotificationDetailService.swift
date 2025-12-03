//
//  OvertimeNotificationDetailService.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import Foundation

/// Service for handling overtime notification detail API operations
/// Completely separate from NotificationService
final class OvertimeNotificationDetailService: OvertimeNotificationDetailProtocol, AdminNotificationDetailProtocol {
    
    static let shared = OvertimeNotificationDetailService()
    private init() {}
    
    func getStaffOvertimeNotificationDetail(notificationID: String) async throws -> NotificationStaffOvertimeDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: OvertimeNotificationDetailEndpoints.staffOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: NotificationStaffOvertimeDetailResponse.self,
            requiresAuth: true
        )
    }
    
    func getStudentOvertimeNotificationDetail(notificationID: String) async throws -> NotificationOvertimeDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: OvertimeNotificationDetailEndpoints.studentOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: NotificationOvertimeDetailResponse.self,
            requiresAuth: true
        )
    }
    
    func getAdminOvertimeNotificationDetail(notificationID: String) async throws -> AdminNotificationDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: OvertimeNotificationDetailEndpoints.adminOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: AdminNotificationDetailResponse.self,
            requiresAuth: true
        )
    }
    
    func getAdminOvertimeNotificationDetailAsStaff(notificationID: String) async throws -> NotificationStaffOvertimeDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: OvertimeNotificationDetailEndpoints.adminOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: NotificationStaffOvertimeDetailResponse.self,
            requiresAuth: true
        )
    }
    
    func getAdminOvertimeNotificationDetailAsStudent(notificationID: String) async throws -> NotificationOvertimeDetailResponse {
        return try await NetworkManager.shared.fetchData(
            from: OvertimeNotificationDetailEndpoints.adminOvertimeNotificationDetail(notificationID: notificationID),
            method: HTTPMethod.GET,
            type: NotificationOvertimeDetailResponse.self,
            requiresAuth: true
        )
    }
}

