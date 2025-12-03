//
//  leaveDetailNotification.swift
//  RDA
//
//  Created by MacBook on 11/29/25.
//
import SwiftUI

struct LeaveDetailNotificationModel: Codable {
    let message, status, requestedTime: String
    let payload: LeaveDetailNotification
}

struct LeaveDetailNotification: Codable {
    let leaveID: String
    let startedDate: String
    let endedDate: String
    let shiftType: String
    let reason: String
    let statusType: String
    let adminResponseDTO: AdminResponseDTO?
    let appUser: AppUser?
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt, adminResponseDTO
    }
}
