//
//  StaffLeaveRequestResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//
import Foundation

struct StaffLeaveResponse: Codable {
    let message, status, requestedTime: String
    let payload: StaffLeavePayload
}


struct StaffLeavePayload: Codable {
    let items: [StaffLeaveitem]
    let pagination: Pagination
}

struct StaffLeaveitem: Codable {
    let leaveID, leaveType, startedDate, endedDate: String
    let shiftType: ShiftType
    let reason: String
    let statusType: Status
    let createdAt: String?
    let updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case leaveType, startedDate, endedDate, shiftType, reason, statusType, createdAt, updatedAt, adminResponseDTO
    }
}

