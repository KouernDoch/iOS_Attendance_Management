//
//  AttendanceModels.swift
//  RDA
//
//  Created by Sovanara on 14/10/25.
//

import Foundation
import SwiftUI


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
