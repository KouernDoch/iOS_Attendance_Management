//
//  AttendanceEndPoints.swift
//  RDA
//
//  Created by sovanara  on 10/11/25.
//

import Foundation

enum AttendanceEndPoints {
    static let baseURL = APIEndpoints.baseURL    
    static var getAttendance: String {
        return "\(baseURL)/attendance"
    }
    
    
    static var onTimeAttendance: String {
            return "\(baseURL)/attendance?page=1&size=10&attendanceFilter=ON_TIME"
    }

    static var lateAttendance: String {
        return "\(baseURL)/attendance?page=1&size=10&attendanceFilter=LATE"
    }
    
    static var permissionAttendance: String {
        return "\(baseURL)/attendance?page=1&size=10&attendanceFilter=PERMISSION"
    }

    static var missCheckAttendance: String {
        return "\(baseURL)/attendance?page=1&size=10&attendanceFilter=MISS_SCAN"
    }

    static var earlyLeaveAttendance: String {
        return "\(baseURL)/attendance?page=1&size=10&attendanceFilter=EARLY_LEAVE"
    }
    
    // Admin
    
    
    static var getAllAttendance: String {
        return "\(baseURL)/attendanceV2/admin/all"
    }
    
    // admin for filter
    
    static func filterByRole(role : String) -> String {
        return "\(baseURL)/attendanceV2/admin/all?page=1&size=10&role=\(role)"
    }
        
    
    

    
//    static var checkin: String {
//        return "\(baseURL)/attendanceV2/checkin"
//    }
//    
//    static var checkout: String {
//        return "\(baseURL)/attendanceV2/checkout"
//    }
}

