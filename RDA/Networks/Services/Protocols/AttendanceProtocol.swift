//
//  AttendanceProtocol.swift
//  RDA
//
//  Created by sovanara  on 10/11/25.
//

import Foundation
import Combine

protocol AttendanceServiceProtocol {
    func getOwnAttendance(
        page: Int,
        size: Int,
        month: String?,
        attendanceFilter: String?
    ) async throws -> StudentAttendanceResponse
    
    // Staff
    func getOwnStaffAttendance(
        page: Int,
        size: Int,
        month: String?,
        attendanceFilter: String?
    ) async throws -> StaffAttendanceResponse
    
    // Admin 
    func getAllAttendance(
        page: Int,
        size: Int,
        role: String?,
        classId: String?,
        attendanceStatus: String?,
        fromDate: String?,
        toDate: String?,
        date: String?,
        name: String?
    ) async throws -> AdminAttendanceResponse
    
    func getRoleFilterAttendance(role: String) async throws -> AdminAttendanceResponse
    
    func swipeToUpdateCheckIn(userId : String, attendanceID: String) async throws -> AdminAttendanceResponse
    
    func swipeToUpdateCheckOut(userId : String, attendanceID: String) async throws -> AdminAttendanceResponse
    
    func getAllClasses() async throws -> GetAllClassModel

}
