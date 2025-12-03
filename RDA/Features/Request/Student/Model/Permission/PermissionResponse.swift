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
    let items: [Item]
    let pagination: Pagination
}

struct Item: Codable {
    let permissionID: String
    let appUser: AppUser?
    let categoryType: String?
    let requestDate: String
    let requestTime: String?
    let shift: String
    let reason: String?
    var status: Status
    let createdAt, updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case permissionID = "permissionId"
        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt, adminResponseDTO
    }
}

struct AppUser: Codable {
    let userID, fullName: String
    let className: String?
    let email: String
    let userInfo: UserInfor
//    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, className, email, userInfo /*createdAt, updatedAt*/
    }
}

struct AdminResponseDTO: Codable {
    let responseDialog: String?
}

struct UserInfor: Codable {
    let role: String
    let imageURL: String?
    let university: String?
    
    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}

struct Pagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int
}
enum Status: String, Codable, CaseIterable {
    case pending = "PENDING"
    case approved = "APPROVED"
    case rejected = "REJECTED"
}


