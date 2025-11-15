//
//  AttendanceService.swift
//  RDA
//

import Foundation

class AttendanceService: AttendanceServiceProtocol {
    static let shared = AttendanceService()
    private let networkManager = NetworkManager.shared
    
    private init() {}
    
    // for Student
    func getOwnAttendance(
        page: Int = 1,
        size: Int = 10,
        month: String? = nil,
        attendanceFilter: String? = nil
    ) async throws -> StudentAttendanceResponse {
        let endpoint = AttendanceEndPoints.getAttendance(
            page: page,
            size: size,
            month: month,
            attendanceFilter: attendanceFilter
        )
        
        return try await networkManager.fetchData(
            from: endpoint,
            method: .GET,
            type: StudentAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    
//    for staff
    func getOwnStaffAttendance(
        page : Int = 1,
        size : Int = 10,
        month: String? = nil,
        attendanceFilter: String? = nil
    ) async throws -> StaffAttendanceResponse {
        let endpoint = AttendanceEndPoints.getAttendance(
            page: page,
            size: size,
            month: month,
            attendanceFilter: attendanceFilter
        )
        
        return try await networkManager.fetchData(
            from: endpoint,
            method: .GET,
            type: StaffAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    
    // for admin
    func getAllAttendance() async throws -> AdminAttendanceResponse {
        return try await networkManager.fetchData(
            from: AttendanceEndPoints.getAllAttendance,
            method: .GET,
            type: AdminAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func getRoleFilterAttendance(role: String) async throws -> AdminAttendanceResponse {
        return try await networkManager.fetchData(
            from: AttendanceEndPoints.filterByRole(role: role),
            method: .GET,
            type: AdminAttendanceResponse.self,
            requiresAuth: true
        )
    }
}
