//
//  StudentLeaveResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation

struct StudentLeaveResponse: Codable {
    let message, status, requestedTime: String
    let payload: StudentLeavePayload
}



struct StudentLeavePayload: Codable {
    let items: [StudentLeaveitem]
    let pagination: Pagination
}

struct StudentLeaveitem: Codable {
    let leaveID: String
    let leaveType: String?
    let startedDate, endedDate: String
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


struct DeleteResponse: Codable {
    let message, status, requestedTime: String
}

