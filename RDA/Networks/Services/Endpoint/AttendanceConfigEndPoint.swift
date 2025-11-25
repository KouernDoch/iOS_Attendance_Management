//
//  AttendanceConfigEndPoint.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

struct AttendanceConfigEndPoint{
    static let baseUrl = APIEndpoints.baseURL
    
    static func getAttendanceConfig() -> String {
        return "\(baseUrl)/setting/attendance-config"
    }
    
    static func createAttendanceConfig() -> String {
        return "\(baseUrl)/setting/attendance"
    }
}
