//
//  OvertimeResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 10/30/25.
//

import Foundation


struct OvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: OvertimePayload
}


struct OvertimePayload: Codable {
    let items: [PayloadItem]
    let pagination: Pagination
}


struct PayloadItem: Codable {
    let overtimeID, requestTime: String
    let startedTime, endedTime: EdTime
    let objective, duration: String
    var status: Status
    let isWeekDay: Bool
    let rejectionReason: String
    let currentUser: CurrentUserInfo
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, rejectionReason, currentUser, createdAt, updatedAt
    }
}


struct CurrentUserInfo: Codable {
    let userID, fullName, email: String
    let userInfo: UserInfoOvertime
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo, createdAt, updatedAt
    }
}


struct UserInfoOvertime: Codable {
    let role: String
    let imageURL: String
    let university: String
    
    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}


//struct AdditionalProp: Codable {
//}


struct EdTime: Codable {
    let hour, minute, second, nano: Int
}


//struct Pagination: Codable {
//    let totalElements, currentPage, pageSize, totalPages: Int
//}
