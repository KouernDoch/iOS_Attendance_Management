//
//  AttendanceConfigModel.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

struct AttendanceConfigResponse: Codable {
    let message, status, requestedTime: String
    let payload: AttendanceConfigPayload
}

struct AttendanceConfigPayload: Codable {
    let settingConfigID, checkInTime, checkOutTime: String
    let isBreakTimeEnable: Bool
    let breakTimeStart, breakTimeEnd, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case settingConfigID = "settingConfigId"
        case checkInTime, checkOutTime, isBreakTimeEnable, breakTimeStart, breakTimeEnd, createdAt, updatedAt
    }
}

struct AttendanceConfigRequest: Codable {
    let checkInTime, checkOutTime: String
    let isBreakTimeEnable: Bool
    let breakTimeStart, breakTimeEnd: String
}
