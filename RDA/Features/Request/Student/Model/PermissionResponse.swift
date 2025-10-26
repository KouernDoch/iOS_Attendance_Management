//
//  PermissionResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 10/23/25.
//

import Foundation

struct PermissionResponse : Codable {
    let message, status, requestedTime: String
    let payload: PermissionPayload
}

struct PermissionPayload : Codable {
    let permissionID: String
    let appUser: AppUser
    let categoryType, requestDate, leaveTime, arriveTime: String
    let shift, reason, status, createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, leaveTime, arriveTime, shift, reason, status, createdAt, updatedAt
    }
}

struct AppUser: Codable {
    let userID, fullName, email: String
    let userInfo: UserInfor
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo, createdAt, updatedAt
    }
}

struct UserInfor: Codable {
    let role: String
    let imageURL: String
    let university: String
    
    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}
