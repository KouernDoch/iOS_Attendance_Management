//
//  WarningAlertSettingResponse.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//

import Foundation

struct WarningAlertSettingResponse: Codable {
    let message, status, requestedTime: String
    let payload: WarningAlertSettingPayload?
}

struct WarningAlertSettingPayload: Codable {
    let statisticConfigID: String
    let totalScore: Int
    let late: Double
    let leave: Double
    let gotOutSide, leaveEarly,absent : Double
    let maxLate, maxLeave, maxAbsent: Int
    let maxGotOut, maxLeaveEarly: Int
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case statisticConfigID = "statisticConfigId"
        case totalScore, late, leave, gotOutSide, leaveEarly, absent, maxLate, maxLeave, maxAbsent, maxGotOut, maxLeaveEarly, createdAt, updatedAt
    }
}

struct WarningAlertSettingRequest: Codable {
    let totalScore: Int
    let late: Double
    let leave: Double
    let gotOutSide: Double
    let leaveEarly: Double
    let absent: Double
    let maxLate: Int
    let maxLeave: Int
    let maxAbsent: Int
    let maxGotOut: Int
    let maxLeaveEarly: Int
}

