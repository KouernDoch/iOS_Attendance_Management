//
//  Stud.swift
//  RDA
//
//  Created by Eang Kimlong on 11/18/25.
//

//struct StudentLeaveResponseDetail: Codable {
//    let message, status, requestedTime: String
//    let payload: LeavePayload
//}
struct StudentLeaveResponseDetail: Codable {
    let message, status, requestedTime: String
    let payload: StudentLeaveDetailPayload
}


struct StudentLeaveDetailPayload: Codable {
    let leaveID: String
    let leaveType: String?
    let startedDate, endedDate: String
    let shiftType: ShiftType
    let reason: String
    let statusType: Status
    let appUser: StudentAppUser?
    let createdAt, updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case leaveType, startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt, adminResponseDTO
    }
}


struct StudentAppUser: Codable {
    let userID, fullName, email, className: String
    let userInfo: StudentUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}


struct StudentUserInfo: Codable {
    let role: String
    let imageURL: String
    let phoneNumber: String
    let username : String

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case phoneNumber = "phone_number"
        case username
    }
}
