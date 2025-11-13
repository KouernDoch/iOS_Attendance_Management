//
//  AttendanceProtocol.swift
//  RDA
//
//  Created by sovanara  on 10/11/25.
//

import Foundation
import Combine

protocol AttendanceServiceProtocol {
    // Student
    func getOwnAttendance() async throws -> StudentAttendanceResponse
    
    // only student and staff
    func onTimeFilterAttendance() async throws -> StudentAttendanceResponse
    func lateFilterAttendance() async throws -> StudentAttendanceResponse
    func earlyLeaveFilterAttendance() async throws -> StudentAttendanceResponse
    func permissionAttendance() async throws -> StudentAttendanceResponse
    func missCheckFilterAttendance() async throws -> StudentAttendanceResponse
    
    // staff
    func getOwnStaffAttendance() async throws -> StaffAttendanceResponse
    
    
    // admin
    func getAllAttendance() async throws -> AdminAttendanceResponse
    
    // admin filter role
    
    func getRoleFilterAttendance(role: String) async throws -> AdminAttendanceResponse
    
}
