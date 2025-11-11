//
//  StaffAttendanceModel.swift
//  RDA
//
//  Created by sovanara  on 30/10/25.
//

import Foundation
import SwiftUI

struct StaffAttendanceResponse: Codable {
    let payload: StaffPayload?
}

struct StaffPayload: Codable {
    let items: [StaffItem]?
    let pagination: StaffAttendancePagination?
}

struct StaffItem: Codable {
    let attendanceID, checkIn, checkInStatus, checkOut: String?
    let checkOutStatus, dateStatus, createAt, updateAt: String?

    enum CodingKeys: String, CodingKey {
        case attendanceID = "attendanceId"
        case checkIn, checkInStatus, checkOut, checkOutStatus, dateStatus, createAt, updateAt
    }
}

struct StaffAttendancePagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int?
}
