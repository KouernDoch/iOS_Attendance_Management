//
//  PermissionDetailResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 10/28/25.
//

import Foundation

struct PermissionDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: PermissionDetail
}

struct PermissionDetail: Codable {
    let permissionID: String
    let appUser: AppUser?
    let categoryType:String?
    let requestDate, requestTime: String
    let shift: ShiftType
    let reason: String?
    var status: Status
    let createdAt, updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt, adminResponseDTO
    }
}
