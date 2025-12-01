//
//  AdminPermissionResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/9/25.
//

import Foundation

struct AdminPermissionResponse: Codable {
    let message, status, requestedTime: String
    let payload: OTPayload
}

struct OTPayload: Codable {
    let items: [ItemAdmin]
    let pagination: Pagination
}

struct ItemAdmin: Codable {
    let permissionID: String
    let appUser: AppUser
    let categoryType: String?
    let requestDate, requestTime, shift: String
    let reason: String?
    let status: Status
    let createdAt, updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt, adminResponseDTO
    }
}


