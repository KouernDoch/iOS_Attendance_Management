//
//  WarningAlertSettingService.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

class WarningAlertSettingService: WarningAlertSettingProtocol {
    static let shared = WarningAlertSettingService()
    init() {}
    
    func getWarningAlertSetting() async throws -> WarningAlertSettingResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: WarningAlertSettingEndPoint.getWarningAlertSetting(),
            method: .GET,
            type: WarningAlertSettingResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func createWarningAlertSetting(requestBody: WarningAlertSettingRequest) async throws -> WarningAlertSettingResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: WarningAlertSettingEndPoint.createWarningAlertSetting(),
            method: .POST,
            type: WarningAlertSettingResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
}
