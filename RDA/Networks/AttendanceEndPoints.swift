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
        return "\(baseURL)/attendance?page=1&size=10"
    }
    
//    static var checkin: String {
//        return "\(baseURL)/attendanceV2/checkin"
//    }
//    
//    static var checkout: String {
//        return "\(baseURL)/attendanceV2/checkout"
//    }
}

