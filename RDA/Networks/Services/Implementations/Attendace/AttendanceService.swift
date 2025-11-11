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

    
    func getOwnAttendance() async throws -> StudentAttendanceResponse {
        return try await NetworkManager.shared.fetchData(
            from: AttendanceEndPoints.getAttendance,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func getOwnStaffAttendance() async throws -> StaffAttendanceResponse {
        return try await NetworkManager.shared.fetchData(
            from: AttendanceEndPoints.getAttendance,
            method: .GET,
            type: StaffAttendanceResponse.self,
            requiresAuth: true
        )
    }

    
    
    
    
}

