//
//  WarningAlertSettingEndPoint.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//

import Foundation

struct WarningAlertSettingEndPoint {
    static let baseUrl = APIEndpoints.baseURL
    
    static func getWarningAlertSetting() -> String {
        return "\(baseUrl)/setting/statistic-config"
    }
    
    static func createWarningAlertSetting() -> String {
        return "\(baseUrl)/setting/statistic"
    }
}
