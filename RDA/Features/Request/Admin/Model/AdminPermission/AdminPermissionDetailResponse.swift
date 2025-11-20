//
//  AdminPermissionDetailResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/9/25.
//

struct AdminPermissionDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: AdminPermissionDetail
}

struct AdminPermissionDetail: Codable {
    let permissionID: String
    let appUser: AppUser
    let categoryType, requestDate, requestTime, shift: String
    let reason: String
    var status: Status
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt
    }
}
