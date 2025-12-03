//
//  StaffPermissionDetailResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation

struct StaffPermissionDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: StaffPermissionDetail
}

struct StaffPermissionDetail: Codable {
    let permissionID: String
    let appUser: AppUser?
    let categoryType, requestDate, requestTime: String
    let shift: ShiftType
    let reason: String
    var status: Status
    let createdAt, updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt, adminResponseDTO
    }
}
