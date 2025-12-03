//
//  AdminOvertime.swift
//  RDA
//
//  Created by Eang Kimlong on 11/3/25.
//

import Foundation

struct AdminOvertimeResponse: Codable {
    let message, status, requestedTime: String
    let payload: AdminOTPayload
}

struct AdminOTPayload: Codable {
    let items: [AdminOTItemPayload]
    let pagination: Pagination
}

struct AdminOTItemPayload: Codable {
    let standbyInstructorID, dutyDate: String
    let instructor: [AdminOTInstructor]
    let startTime, endTime: String
    let isWeekday: Bool
    let status: Status
    let isApproved: Bool
    let isCompleted: Bool
    let totalStudentOvertimes: Int
    let studentsWithOvertime: [StudentsWithOvertime]
    let createdAt, updatedAt: String?
    let duration, objective: String?

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, isWeekday, status, isApproved, isCompleted, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt, duration, objective
    }
}


struct AdminOTInstructor: Codable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: AdminOTInstructorUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}

struct AdminOTInstructorUserInfo: Codable {
    let role: String
    let imageURL: String?
    let university: String?
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university, createdAt, updatedAt
    }
}


struct StudentsWithOvertime: Codable {
    let overtimeID: String
    let requestTime: String
    let startedTime, endedTime, objective: String
    let duration: String
    let status: Status
    let isWeekDay: Bool
    let currentUser: AdminOTCurrentUser
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case overtimeID = "overtimeId"
        case requestTime, startedTime, endedTime, objective, duration, status, isWeekDay, currentUser, createdAt, updatedAt
    }
}


struct AdminOTCurrentUser: Codable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: AdminOTCurrentUserUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}


struct AdminOTCurrentUserUserInfo: Codable {
    let role: Role
    let imageURL: String?
    let university: String?
    let createdAt, updatedAt: String?
    let additionalProp1, additionalProp2, additionalProp3: AdditionalProp?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university, additionalProp1, additionalProp2, additionalProp3, createdAt, updatedAt
    }
}

enum Role: String, Codable {
    case student = "student"
}
