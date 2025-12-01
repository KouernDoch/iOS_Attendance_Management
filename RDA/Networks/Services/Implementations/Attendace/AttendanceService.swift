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
        size: Int = 31,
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
    
    // for staff
    func getOwnStaffAttendance(
        page: Int = 1,
        size: Int = 31,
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
    func getAllAttendance(
        page: Int = 1,
        size: Int = 31,
        role: String? = nil,
        classId: String? = nil,
        attendanceStatus: String? = nil,
        fromDate: String? = nil,
        toDate: String? = nil,
        date: String? = nil,
        name: String? = nil
    ) async throws -> AdminAttendanceResponse {
        let endpoint = AttendanceEndPoints.getAllAttendance(
            page: page,
            size: size,
            role: role,
            classId: classId,
            attendanceStatus: attendanceStatus,
            fromDate: fromDate,
            toDate: toDate,
            date: date,
            name: name
        )
        
        return try await networkManager.fetchData(
            from: endpoint,
            method: .GET,
            type: AdminAttendanceResponse.self,
            requiresAuth: true
        )
    }
    
    func getRoleFilterAttendance(role: String) async throws -> AdminAttendanceResponse {
        return try await getAllAttendance(role: role, date: nil, name: nil)
    }
    
    func swipeToUpdateCheckIn(userId : String, attendanceID: String) async throws -> AdminAttendanceResponse {
        return try await networkManager.putData(
            to: AttendanceEndPoints.adminSwipeCheckIn(userId: userId , attendanceId: attendanceID),
            requiresAuth: true,
            type: AdminAttendanceResponse.self
        )
    }
    
    func swipeToUpdateCheckOut(userId : String, attendanceID: String) async throws -> AdminAttendanceResponse {
        return try await networkManager.putData(
            to: AttendanceEndPoints.adminSwipeCheckOut(userId: userId, attendanceId: attendanceID),
            requiresAuth:  true,
            type: AdminAttendanceResponse.self
        )
    }
    
    func getAllClasses() async throws -> GetAllClassModel {
        return try await networkManager.fetchData(
            from: AttendanceEndPoints.allClasses(),
            method: .GET,
            type: GetAllClassModel.self,
            requiresAuth: true
        )
    }
}
