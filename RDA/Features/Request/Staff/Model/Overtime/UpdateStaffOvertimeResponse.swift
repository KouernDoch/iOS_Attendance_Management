//
//  UpdateStaffOvertimeResponse.swift
//  RDA
//
//  Created by So Chetra on 17/11/25.
//
import Foundation

struct UpdateStaffOvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: UpdateStaffOvertimePayload?
}

struct UpdateStaffOvertimePayload: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [StaffOvertimeDetailCurrentUser]?
    let startTime, endTime: String
    let isWeekday: Bool
    let status: Status
    let isApproved: Bool
    let duration: String?
    let objective: String?
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StudentOvertime]?
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, status, isApproved, duration, objective, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt
        case isWeekday = "isWeekday"
    }
}

struct UpdateStaffOvertimeRequest: Codable {
    let dutyDate, startTime, endTime, objective: String
}
