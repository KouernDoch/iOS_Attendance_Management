//
//  AttendanceModels.swift
//  RDA
//
//  Created by Sovanara on 14/10/25.
//

import Foundation
import SwiftUI

//struct AdminAttendanceModel: Identifiable, Codable {
//    var id = UUID()
//    var fullName: String
//    var date: Date
//    var checkInTime: String
//    var checkOutTime: String?
//    var status: AttendanceStatus
//    var isPermissionApproved: Bool
//    
//    enum CodingKeys: String, CodingKey {
//        case fullName, date, checkInTime, checkOutTime, status, isPermissionApproved
//    }
//    
//    var checkInStatus: AttendanceStatus {
//        if checkInTime == "00:00" {
//            return isPermissionApproved ? .permission : .missCheckIn
//        }
//        
//        let formatter = DateFormatter()
//        formatter.dateFormat = "HH:mm"
//        formatter.locale = Locale(identifier: "en_US_POSIX")
//        
//        guard let checkInDate = formatter.date(from: checkInTime) else {
//            return .missCheckIn
//        }
//        
//        let calendar = Calendar.current
//        let checkInHour = calendar.component(.hour, from: checkInDate)
//        let checkInMinute = calendar.component(.minute, from: checkInDate)
//    
//        
//        if checkInHour < 8 || (checkInHour == 8 && checkInMinute == 0) {
//            return .checkIn
//        } else {
//            return .lateCheckIn
//        }
//    }
//    
//    var checkOutStatus: AttendanceStatus {
//        guard let checkOutTime = checkOutTime, checkOutTime != "00:00" else {
//            return isPermissionApproved ? .permission : .missCheckOut
//        }
//        
//        let formatter = DateFormatter()
//        formatter.dateFormat = "HH:mm"
//        formatter.locale = Locale(identifier: "en_US_POSIX")
//        
//        guard let checkOutDate = formatter.date(from: checkOutTime) else {
//            return .missCheckOut
//        }
//        
//        let calendar = Calendar.current
//        let checkOutHour = calendar.component(.hour, from: checkOutDate)
//        
//        if checkOutHour < 17 {
//            return .earlyCheckOut
//        } else {
//            return .checkOut
//        }
//    }
//    
//    var displayStatus: AttendanceStatus {
//        if checkInTime == "00:00" {
//            return checkInStatus
//        } else if checkOutTime == nil || checkOutTime == "00:00" {
//            return checkInStatus
//        } else {
//            return checkOutStatus
//        }
//    }
//}


struct AdminAttendanceResponse: Codable {
    var payload: AdminPayload?
    var error : String?
}

struct AdminPayload: Codable {
    var items: [AdminAttendanceItem]?
    let pagination: AdminPagination?
}

struct AdminAttendanceItem: Codable {
    let attendanceID: String
    var checkIn: String?
    let checkInStatus: String?
    var checkOut: String?
    let checkOutStatus: String?
    let dateStatus: String?
    let createAt: String?
    let updateAt: String?
    let attendanceUserDTO: AttendanceUserDTO?

    enum CodingKeys: String, CodingKey {
        case attendanceID = "attendanceId"
        case checkIn, checkInStatus, checkOut, checkOutStatus, dateStatus, createAt, updateAt, attendanceUserDTO
    }
}

struct AttendanceUserDTO: Codable {
    let userID: String?
    let userName: String?
    let imageURL: String?
    let info: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case userName
        case imageURL = "imageUrl"
        case info
    }
}

struct AdminPagination: Codable {
    let totalElements: Int?
    let currentPage: Int?
    let pageSize: Int?
    let totalPages: Int?
}
