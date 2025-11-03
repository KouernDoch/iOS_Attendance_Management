//
//  AdminOvertime.swift
//  RDA
//
//  Created by Eang Kimlong on 11/3/25.
//

import Foundation

struct AdminOvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: AdminOvertimePayload
}


struct AdminOvertimePayload: Codable {
    let items: [AdminOvertimeItem]
    let pagination: AdminOvertimePagination
}


struct AdminOvertimeItem: Codable {
    let overtimeID, requestTime, startedTime, endedTime: String
    let objective, duration: String
    var status : Status
    let isWeekDay: Bool
    let currentUser: CurrentUserOvertime
    let instructorStandbys: [InstructorStandbyOvertime]
    let className, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status,
             isWeekDay, currentUser, instructorStandbys, className, createdAt, updatedAt
    }
}


struct CurrentUserOvertime: Codable {
    let fullName: String
    let userInfo: UserInfoOT
}


struct UserInfoOT: Codable {
    let role: String
    let imageURL: String
    let university: String

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}


struct InstructorStandbyOvertime: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: InstructorOvertime
    let startTime, endTime: String

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime
    }
}


struct InstructorOvertime: Codable {
    let name : String
}


struct AdminOvertimePagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
}
