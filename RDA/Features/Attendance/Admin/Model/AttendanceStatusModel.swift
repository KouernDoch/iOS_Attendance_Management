//
//  AttendanceStatusModel.swift
//  RDA
//
//  Created by sovanara  on 30/10/25.
//

import Foundation
import SwiftUI

struct AttendanceStatusModel {
    var status: String
    var checkIn: Date?
    var checkOut: Date?
    var date: Date
    
    init(
        status: String,
        checkIn: Date? = nil,
        checkOut: Date? = nil,
        date: Date
    ) {
        self.status = status
        self.checkIn = checkIn
        self.checkOut = checkOut
        self.date = date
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
    
    init(fromBackend status: String, isCheckOut: Bool = false) {
        let normalizedStatus = status.uppercased().trimmingCharacters(in: .whitespaces)
        
        switch normalizedStatus {
        case "ON_TIME" :
            self = isCheckOut ? .checkOut : .checkIn
        case "CHECK_IN", "CHECKIN", "ON TIME":
            self = .checkIn
        case "LATE", "LATE_CHECK_IN", "LATECHECKIN", "LATE CHECK IN":
            self = .lateCheckIn
        case "CHECK_OUT", "CHECKOUT", "CHECK OUT":
            self = .checkOut
        case "EARLY_LEAVE", "EARLY_CHECK_OUT", "EARLYCHECKOUT", "EARLY LEAVE", "EARLY CHECK OUT":
            self = .earlyCheckOut
        case "PERMISSION":
            self = .permission
        case "MISS_CHECK_IN", "MISSCHECKIN", "MISS CHECK IN", "MISS_CHECK", "MISSCHECK":
            self = .missCheckIn
        case "MISS_CHECK_OUT", "MISSCHECKOUT", "MISS CHECK OUT":
            self = .missCheckOut
        default:
            if isCheckOut {
                print("Unknown attendance status: '\(status)' - defaulting to missCheckOut")
                self = .missCheckOut
            } else {
                print("Unknown attendance status: '\(status)' - defaulting to missCheckIn")
                self = .missCheckIn
            }
        }
    }
}
