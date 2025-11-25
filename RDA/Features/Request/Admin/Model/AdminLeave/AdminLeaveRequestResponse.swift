//
//  AdminLeaveRequestResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/12/25.
//

struct AdminLeaveRequestResponse: Codable {
    let message, status, requestedTime: String
    let payload: [AdminLeaveRequestPayload]
}


struct AdminLeaveRequestPayload: Codable {
    let leaveID, startedDate, endedDate: String
    let shiftType: ShiftType
    let reason: String
    let statusType: Status
    let appUser: AdminAppUser
    let createdAt, updatedAt: String?
    let leaveType: LeaveType?
    let adminResponseDTO: AdminResponseDTO?

    enum CodingKeys: String, CodingKey {
        case leaveID = "leaveId"
        case startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt, leaveType, adminResponseDTO
    }
}
struct AdminAppUser: Codable {
    let userID, fullName, email: String
    let className: String?
    let userInfo: AdminUserInfo
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, className, userInfo, createdAt, updatedAt
    }
}

struct AdminUserInfo: Codable {
    let role: String
    let imageURL: String?
    let university: String?
    let additionalProp1, additionalProp2, additionalProp3: AdditionalProp?

    enum CodingKeys: String, CodingKey {
        case role
        case imageURL = "image_url"
        case university, additionalProp1, additionalProp2, additionalProp3
    }
}

enum LeaveType: String, Codable {
    case annualLeave = "ANNUAL_LEAVE"
    case sickLeave = "SICK_LEAVE"
    case specialLeave = "SPECIAL_LEAVE"
}
struct AdditionalProp: Codable {
}



////
////  AdminLeaveRequestResponse.swift
////  RDA
////
////  Created by Eang Kimlong on 11/12/25.
////
//
//struct AdminLeaveRequestResponse: Codable {
//    let message, status, requestedTime: String
//    let payload: AdminLeavePayload
//}
//
//struct AdminLeavePayload: Codable {
//    let items: [AdminLeaveRequestPayload]
//    let pagination: Pagination
//}
//
//struct AdminLeaveRequestPayload: Codable {
//    let leaveID, startedDate, endedDate: String
//    let shiftType: ShiftType
//    let reason: String
//    let statusType: Status
//    let appUser: AdminAppUser
//    let createdAt, updatedAt: String?
//    let leaveType: LeaveType?
//    let adminResponseDTO: AdminResponseDTO?
//
//    enum CodingKeys: String, CodingKey {
//        case leaveID = "leaveId"
//        case startedDate, endedDate, shiftType, reason, statusType, appUser, createdAt, updatedAt, leaveType, adminResponseDTO
//    }
//}
//struct AdminAppUser: Codable {
//    let userID, fullName, email: String
//    let className: String?
//    let userInfo: AdminUserInfo
//    let createdAt, updatedAt: String?
//
//    enum CodingKeys: String, CodingKey {
//        case userID = "userId"
//        case fullName, email, className, userInfo, createdAt, updatedAt
//    }
//}
//
//struct AdminUserInfo: Codable {
//    let role: String
//    let imageURL: String?
//    let university: String?
//    let additionalProp1, additionalProp2, additionalProp3: AdditionalProp?
//
//    enum CodingKeys: String, CodingKey {
//        case role
//        case imageURL = "image_url"
//        case university, additionalProp1, additionalProp2, additionalProp3
//    }
//}
//
//enum LeaveType: String, Codable {
//    case annualLeave = "ANNUAL_LEAVE"
//    case sickLeave = "SICK_LEAVE"
//    case specialLeave = "SPECIAL_LEAVE"
//}
//struct AdditionalProp: Codable {
//}
