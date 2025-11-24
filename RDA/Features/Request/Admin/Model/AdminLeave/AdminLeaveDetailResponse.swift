//
//  AdminLeaveDetailResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/14/25.
//

import Foundation

struct AdminLeaveDetailResponse : Codable {
    let message, status, requestedTime: String
    let payload: AdminLeaveDetailPayload
}

struct AdminLeaveDetailPayload: Codable {
    let leaveID, startedDate, endedDate, shiftType: String
    let reason : String
    let statusType: Status
    let appUser: AppUserAdmin
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt
    }
}

struct AppUserAdmin: Codable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: UserInfoAdmin
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}


struct UserInfoAdmin: Codable {
    let role: String?
    let imageURL: String?
    let university: String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}
