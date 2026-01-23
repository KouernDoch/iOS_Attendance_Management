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
        case .checkOut: return "Check-Out"
        case .checkIn, .lateCheckIn: return "Check-Out"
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
        case "MISS_SCAN", "MISSSCAN", "MISS SCAN":
            self = isCheckOut ? .missCheckOut : .missCheckIn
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

enum ExportStatus: String, CaseIterable, Identifiable {
    case all = "ALL"
    case onTime = "ON_TIME"
    case late = "LATE"
    case permission = "PERMISSION"
    case missScan = "MISS_SCAN"
    case earlyLeave = "EARLY_LEAVE"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .all: return "All Status"
        case .onTime: return "On Time"
        case .late: return "Late"
        case .permission: return "Permission"
        case .missScan: return "Miss Scan"
        case .earlyLeave: return "Early Leave"
        }
    }
    
    var localizedKey: String {
        switch self {
        case .all: return "all_status"
        case .onTime: return "on_time"
        case .late: return "late"
        case .permission: return "permission"
        case .missScan: return "miss_scan"
        case .earlyLeave: return "early_leave"
        }
    }
}
