//
//  StaffLeaveRequestResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//
import Foundation

struct StaffLeaveResponse: Codable {
    let message, status, requestedTime: String
    let payload: [StaffLeavePayload]
}

struct StaffLeaveResponseDetail: Codable {
    let message, status, requestedTime: String
    let payload: StaffLeavePayload
}

struct StaffLeavePayload: Codable {
    let leaveID, leaveType, startedDate, endedDate: String
    let shiftType: ShiftType
    let reason: String
    let statusType: Status
    let appUser: AppUser
    let createdAt: String?
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case leaveType, startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt
    }
}

//struct DeleteResponse: Codable {
//    let message, status, requestedTime: String
//}
