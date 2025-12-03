//
//  StaffLeaveDetailResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/18/25.
//

struct StaffLeaveResponseDetail: Codable {
    let message, status, requestedTime: String
    let payload: StaffLeaveDetailPayload
}


struct StaffLeaveDetailPayload: Codable {
    let leaveID, leaveType, startedDate, endedDate: String
    let shiftType: ShiftType
    let reason: String
    let statusType: Status
    let appUser: AppUser?
    let createdAt, updatedAt: String?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case leaveType, startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt, adminResponseDTO
    }
}


struct StaffAppUser: Codable {
    let userID, fullName, email, className: String
    let userInfo: StaffUserInfo
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}


struct StaffUserInfo: Codable {
    let role: String
    let imageURL: String
    let university: String

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university
    }
}
