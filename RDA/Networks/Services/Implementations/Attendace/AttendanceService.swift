//
//  AttendanceService.swift
//  RDA
//
//  Created by sovanara  on 10/11/25.
//

import Foundation
import Combine

class AttendanceService: AttendanceServiceProtocol {
    
    
    static let shared = AttendanceService()
    private init() {}

    // for student
    
//    func filterAttendanceByStatus(_ status: AttendanceStatus) async throws -> StudentAttendanceResponse {
//            let endpoint = AttendanceEndPoints.filterAttendanceByStatus(status)
//            
//            return try await NetworkManager.shared.fetchData(
//                from: endpoint,
//                method: .GET,
//                type: StudentAttendanceResponse.self,
//                requiresAuth: true
//            )
//        }
    
    func onTimeFilterAttendance() async throws -> StudentAttendanceResponse {
        let response = AttendanceEndPoints.onTimeAttendance
        return try await NetworkManager.shared.fetchData(
            from: response,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func lateFilterAttendance() async throws -> StudentAttendanceResponse {
        let response = AttendanceEndPoints.lateAttendance
        return try await NetworkManager.shared.fetchData(
            from: response,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func earlyLeaveFilterAttendance() async throws -> StudentAttendanceResponse {
        let response = AttendanceEndPoints.earlyLeaveAttendance
        return try await NetworkManager.shared.fetchData(
            from: response,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func permissionAttendance() async throws -> StudentAttendanceResponse {
        let response = AttendanceEndPoints.permissionAttendance
        return try await NetworkManager.shared.fetchData(
            from: response,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func missCheckFilterAttendance() async throws -> StudentAttendanceResponse {
        let response = AttendanceEndPoints.missCheckAttendance
        return try await NetworkManager.shared.fetchData(
            from: response,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }

    
    // for student
    func getOwnAttendance() async throws -> StudentAttendanceResponse {
        return try await NetworkManager.shared.fetchData(
            from: AttendanceEndPoints.getAttendance,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    // for staff
    func getOwnStaffAttendance() async throws -> StaffAttendanceResponse {
        return try await NetworkManager.shared.fetchData(
            from: AttendanceEndPoints.getAttendance,
            method: .GET,
            type: StaffAttendanceResponse.self,
            requiresAuth: true
        )
    }

    
    func getAllAttendance() async throws -> AdminAttendanceResponse {
        return try await NetworkManager.shared.fetchData(
            from: AttendanceEndPoints.getAllAttendance,
            method: .GET,
            type: AdminAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func getRoleFilterAttendance(role: String) async throws -> AdminAttendanceResponse {
        return try await NetworkManager.shared.fetchData(
            from: AttendanceEndPoints.filterByRole(role: role),
            method: .GET,
            type: AdminAttendanceResponse.self,
            requiresAuth: true
        )
    }
}

