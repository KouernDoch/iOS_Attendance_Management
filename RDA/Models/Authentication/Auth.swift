//
//  Welcome.swift
//  RDA
//
//  Created by Apple on 10/11/25.
//


import Foundation

// MARK: - Welcome
class Auth: Codable {
    let message, status, requestedTime: String
    let payload: Payload

    init(message: String, status: String, requestedTime: String, payload: Payload) {
        self.message = message
        self.status = status
        self.requestedTime = requestedTime
        self.payload = payload
    }
}
// MARK: - Payload
class Payload: Codable {
    let accessToken, refreshToken: String
    let currentUser: CurrentUser

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case currentUser
    }

    init(accessToken: String, refreshToken: String, currentUser: CurrentUser) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.currentUser = currentUser
    }
}

// MARK: - CurrentUser
//class CurrentUser: Codable {
//    let userID, fullName, email: String
//    let userInfo: UserInfo
//    let createdAt, updatedAt: String
//
//    enum CodingKeys: String, CodingKey {
//        case userID = "userId"
//        case fullName, email, userInfo, createdAt, updatedAt
//    }
//
//    init(userID: String, fullName: String, email: String, userInfo: UserInfo, createdAt: String, updatedAt: String) {
//        self.userID = userID
//        self.fullName = fullName
//        self.email = email
//        self.userInfo = userInfo
//        self.createdAt = createdAt
//        self.updatedAt = updatedAt
//    }
//}
//
//// MARK: - UserInfo
//class UserInfo: Codable {
//    let role: String
//    let imageURL: String
//    let university: String
//
//    enum CodingKeys: String, CodingKey {
//        case role
//        case imageURL = "image_url"
//        case university
//    }
//
//    init(role: String, imageURL: String, university: String) {
//        self.role = role
//        self.imageURL = imageURL
//        self.university = university
//    }
//}

class CurrentUser: Codable {
    let userID, fullName, email: String
    let userInfo: UserInfo
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo, createdAt, updatedAt
    }

    init(userID: String, fullName: String, email: String, userInfo: UserInfo, createdAt: String, updatedAt: String) {
        self.userID = userID
        self.fullName = fullName
        self.email = email
        self.userInfo = userInfo
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - UserInfo
class UserInfo: Codable {
    let role: String
    let imageURL: String
    let university: String

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }

    init(role: String, imageURL: String, university: String) {
        self.role = role
        self.imageURL = imageURL
        self.university = university
    }
}
