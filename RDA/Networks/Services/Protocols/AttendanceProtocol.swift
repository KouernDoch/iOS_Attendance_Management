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
    
    func getOwnStaffAttendance() async throws -> StaffAttendanceResponse
}
