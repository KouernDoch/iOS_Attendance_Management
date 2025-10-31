//
//  StaffAttendanceModel.swift
//  RDA
//
//  Created by sovanara  on 30/10/25.
//

import Foundation
import SwiftUI

struct StudentAttendanceModel: Identifiable, Codable {
    var id = UUID()
    var fullName: String
    var date: Date
    var checkInTime: String
    var checkOutTime: String?
    var status: AttendanceStatus
    var isPermissionApproved: Bool
    
    enum CodingKeys: String, CodingKey {
        case fullName, date, checkInTime, checkOutTime, status, isPermissionApproved
    }
    
    var checkInStatus: AttendanceStatus {
        if checkInTime == "00:00" {
            return isPermissionApproved ? .permission : .missCheckIn
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let checkInDate = formatter.date(from: checkInTime) else {
            return .missCheckIn
        }
        
        let calendar = Calendar.current
        let checkInHour = calendar.component(.hour, from: checkInDate)
        let checkInMinute = calendar.component(.minute, from: checkInDate)
    
        
        if checkInHour < 8 || (checkInHour == 8 && checkInMinute == 0) {
            return .checkIn
        } else {
            return .lateCheckIn
        }
    }
    
    var checkOutStatus: AttendanceStatus {
        guard let checkOutTime = checkOutTime, checkOutTime != "00:00" else {
            return isPermissionApproved ? .permission : .missCheckOut
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let checkOutDate = formatter.date(from: checkOutTime) else {
            return .missCheckOut
        }
        
        let calendar = Calendar.current
        let checkOutHour = calendar.component(.hour, from: checkOutDate)
        
        if checkOutHour < 17 {
            return .earlyCheckOut
        } else {
            return .checkOut
        }
    }
    
    var displayStatus: AttendanceStatus {
        if checkInTime == "00:00" {
            return checkInStatus
        } else if checkOutTime == nil || checkOutTime == "00:00" {
            return checkInStatus
        } else {
            return checkOutStatus
        }
    }
}
