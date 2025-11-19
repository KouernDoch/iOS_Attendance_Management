//
//import Foundation
//
//// MARK: - Welcome
//struct TodayRequestPerModel: Codable {
//    let message, status, requestedgTime: String
//    let payload: TodayRequestPerModelPayload
//}
//
//// MARK: - Payload
//struct TodayRequestPerModelPayload: Codable {
//    let items: [Item]
//    let pagination: TodayRequestPerModelPagination
//}
//
//// MARK: - Item
//struct TodayRequestPerModelItem: Codable {
//    let permissionID: String
//    let appUser: TodayRequestPerModelAppUser
//    let categoryType, requestDate, requestTime, shift: String
//    let reason, status, createdAt, updatedAt: String
//
//    enum CodingKeys: String, CodingKey {
//        case permissionID = "permissionId"
//        case appUser, categoryType, requestDate, requestTime, shift, reason, status, createdAt, updatedAt
//    }
//}
//
//// MARK: - AppUser
//struct TodayRequestPerModelAppUser: Codable {
//    let userID, fullName, email: String
//    let userInfo: TodayRequestPerModelUserInfo
//    let createdAt, updatedAt: String
//
//    enum CodingKeys: String, CodingKey {
//        case userID = "userId"
//        case fullName, email, userInfo, createdAt, updatedAt
//    }
//}
//
//// MARK: - UserInfo
//struct TodayRequestPerModelUserInfo: Codable {
//    let role: String
//    let additionalProp1, additionalProp2, additionalProp3: TodayRequestPerModelAdditionalProp
//}
//
//// MARK: - AdditionalProp
//struct TodayRequestPerModelAdditionalProp: Codable {
//}
//
//// MARK: - Pagination
//struct TodayRequestPerModelPagination: Codable {
//    let totalElements, currentPage, pageSize, totalPages: Int
//}


import Foundation
import SwiftUI

// MARK: - PermissionResponse
struct TodayRequestPerModelResponse: Codable {
    let message: String
    let status: String
    let requestedTime: String
    let payload: TodayRequestPerModelPayload
}

// MARK: - PermissionPayload
struct TodayRequestPerModelPayload: Codable {
    let items: [TodayRequestPerModelItem]
    let pagination: TodayRequestPerModelPagination
}

// MARK: - PermissionItem
struct TodayRequestPerModelItem: Codable, Identifiable {
    var id: String { permissionId }
    let permissionId: String
    let appUser: TodayRequestPerModelAppUser
    let categoryType: TodayRequestPerModelCategoryType
    let requestDate: String
    let requestTime: String
    let shift: TodayRequestPerModelShiftType
    let reason: String
    let status: String
    let createdAt: String
    let updatedAt: String
}

// MARK: - CategoryType Enum
enum TodayRequestPerModelCategoryType: String, Codable {
    case leaveEarly = "LEAVE_EARLY"
    case late = "LATE"
    case goOutside = "GO_OUTSIDE"
}

// MARK: - ShiftType Enum
enum TodayRequestPerModelShiftType: String, Codable {
    case morning = "MORNING"
    case afternoon = "AFTERNOON"
}

// MARK: - AppUser
struct TodayRequestPerModelAppUser: Codable {
    let userId: String
    let fullName: String
    let email: String
    let userInfo: TodayRequestPerModelUserInfo
    let createdAt: String
    let updatedAt: String
}

// MARK: - UserInfo
struct TodayRequestPerModelUserInfo: Codable {
    let role: String
    let imageUrl: String?
    let university: String?
//    let additionalProp1: TodayRequestPerModelAdditionalProp
//    let additionalProp2: TodayRequestPerModelAdditionalProp
//    let additionalProp3: TodayRequestPerModelAdditionalProp
    
    enum CodingKeys: String, CodingKey {
        case role
        case imageUrl = "image_url"
        case university
    }
}

// Empty objects
//struct TodayRequestPerModelAdditionalProp: Codable { }

// MARK: - Pagination
struct TodayRequestPerModelPagination: Codable {
    let totalElements: Int
    let currentPage: Int
    let pageSize: Int
    let totalPages: Int
}


extension TodayRequestPerModelCategoryType {
    var color: Color {
        switch self {
        case .leaveEarly:
            return .yellow
        case .late:
            return .red
        case .goOutside:
            return .green
        }
    }
}
