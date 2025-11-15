//
//  StaffAttendanceModel.swift
//  RDA
//
//  Created by sovanara  on 30/10/25.
//

import Foundation
import SwiftUI

struct StudentAttendanceResponse: Codable {
    let payload: StudentPayload?
}

struct StudentPayload: Codable {
    let items: [StudentItem]?
    let pagination: StudentAttendancePagination?
}

struct StudentItem: Codable, Identifiable, Equatable {
    let attendanceID, checkIn, checkInStatus, checkOut: String?
    let checkOutStatus, dateStatus, createAt, updateAt: String?

    var id: String { attendanceID ?? UUID().uuidString }

    enum CodingKeys: String, CodingKey {
        case attendanceID = "attendanceId"
        case checkIn, checkInStatus, checkOut, checkOutStatus, dateStatus, createAt, updateAt
    }
}

struct StudentAttendancePagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int?
}
