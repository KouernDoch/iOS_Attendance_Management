//
//  StudentLeaveResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation

struct StudentLeaveResponse: Codable {
    let message, status, requestedTime: String
    let payload: [LeavePayload]
}

struct StudentLeaveResponseDetail: Codable {
    let message, status, requestedTime: String
    let payload: LeavePayload
}

struct LeavePayload: Codable {
    let leaveID, startedDate, endedDate: String
    let shiftType: ShiftType
    let reason: String
    let statusType: Status
    let appUser: AppUser
    let createdAt, updatedAt: String

        enum CodingKeys: String, CodingKey {
            case leaveID = "leaveId"
            case startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt
        }
}

struct DeleteResponse: Codable {
    let message, status, requestedTime: String
}

