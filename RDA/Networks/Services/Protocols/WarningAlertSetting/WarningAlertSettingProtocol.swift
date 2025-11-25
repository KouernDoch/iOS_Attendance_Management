//
//  WarningAlertSettingProtocol.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

protocol WarningAlertSettingProtocol {
    func getWarningAlertSetting() async throws -> WarningAlertSettingResponse
    func createWarningAlertSetting(requestBody: WarningAlertSettingRequest) async throws -> WarningAlertSettingResponse
}
