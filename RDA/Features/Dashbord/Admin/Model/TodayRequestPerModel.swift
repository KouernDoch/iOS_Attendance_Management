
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
    let categoryType: TodayRequestPerModelCategoryType?
    let requestDate: String
    let requestTime: String
    let shift: TodayRequestPerModelShiftType
    let reason: String?
    let status: String
    let adminResponseDTO: AdminResponseDTO?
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
    let userId, fullName, email: String
    let userInfo: TodayRequestPerModelUserInfo
    let className: String?
//    let createdAt: String
//    let updatedAt: String
}

// MARK: - UserInfo
struct TodayRequestPerModelUserInfo: Codable {
    let role: String
    let image_url: String?
    let university: String?
}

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
