//
//  OvertimeNotificationDetailEndpoints.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import Foundation

/// Endpoints for overtime notification detail operations
/// Completely separate from APIEndpoints
struct OvertimeNotificationDetailEndpoints {
    static let baseURL = APIEndpoints.baseURL
    
    static func staffOvertimeNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/standby-instructor/detail/\(notificationID)"
    }
    
    static func studentOvertimeNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/overtime/overtime-request/\(notificationID)"
    }
    
    static func adminOvertimeNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/admin/notification/\(notificationID)"
    }
}

