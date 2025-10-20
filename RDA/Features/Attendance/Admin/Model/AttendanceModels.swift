//
//  AttendanceModels.swift
//  RDA
//
//  Created by Sovanara on 14/10/25.
//

import Foundation
import SwiftUI

struct AttendanceModel {
    var status: String
    var checkIn : Date?
    var checkOut: Date?
    var date : Date
    var isCheckInApproved : Bool?
    var isCheckOutApproved : Bool?
    
    init(status: String, checkIn: Date? = nil, checkOut: Date? = nil, date: Date, isCheckInApproved: Bool? = nil, isCheckOutApproved: Bool? = nil) {
        self.status = status
        self.checkIn = checkIn
        self.checkOut = checkOut
        self.date = date
        self.isCheckInApproved = isCheckInApproved
        self.isCheckOutApproved = isCheckOutApproved
    }
}


struct AttendanceRecord: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let checkInTime: String
    let checkOutTime: String?
    let status: AttendanceStatus
    let isPermissionApproved: Bool
    
    enum CodingKeys: String, CodingKey {
        case date, checkInTime, checkOutTime, status, isPermissionApproved
    }
    
    // Computed properties for check-in and check-out status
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
    
    // Check status when not Check-in and Check-out time replace by "00:00"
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

enum AttendanceStatus: String, CaseIterable, Codable, Hashable {
    case checkIn = "checkIn"
    case lateCheckIn = "lateCheckIn"
    case checkOut = "checkOut"
    case earlyCheckOut = "earlyCheckOut"
    case permission = "permission"
    case missCheckIn = "missCheckIn"
    case missCheckOut = "missCheckOut"
    
    var color: Color {
        switch self {
        case .checkIn: return .prime
        case .lateCheckIn: return .warning
        case .checkOut: return .prime
        case .earlyCheckOut: return .warning
        case .permission: return .gray
        case .missCheckIn: return .error
        case .missCheckOut: return .error
        }
    }
    
    var text: String {
        switch self {
        case .checkIn: return "Check-In"
        case .lateCheckIn: return "Late Check-In"
        case .checkOut: return "Check-Out"
        case .earlyCheckOut: return "Early Check-Out"
        case .permission: return "Permission"
        case .missCheckIn: return "Miss Check-In"
        case .missCheckOut: return "Miss Check-Out"
        }
    }
    
    var checkOutText: String {
        switch self {
        case .checkIn, .lateCheckIn: return "Check-Out"
        case .checkOut: return "Check-Out"
        case .earlyCheckOut: return "Early Check-Out"
        case .permission: return "Permission"
        case .missCheckIn: return "Miss Check-Out"
        case .missCheckOut: return "Miss Check-Out"
        }
    }
    
    var localizedKey: String {
        switch self {
        case .checkIn: return "on_time"
        case .lateCheckIn: return "late"
        case .checkOut: return "check_out"
        case .earlyCheckOut: return "early_check_out"
        case .permission: return "permission"
        case .missCheckIn: return "miss_check"
        case .missCheckOut: return "miss_check_out"
        }
    }
}

struct AttendanceStatusModel {
    var status: String
    var checkIn: Date?
    var checkOut: Date?
    var date: Date
    var isCheckInApproved: Bool?
    var isCheckOutApproved: Bool?
    
    init(
        status: String,
        checkIn: Date? = nil,
        checkOut: Date? = nil,
        date: Date,
        isCheckInApproved: Bool? = nil,
        isCheckOutApproved: Bool? = nil
    ) {
        self.status = status
        self.checkIn = checkIn
        self.checkOut = checkOut
        self.date = date
        self.isCheckInApproved = isCheckInApproved
        self.isCheckOutApproved = isCheckOutApproved
    }
}
