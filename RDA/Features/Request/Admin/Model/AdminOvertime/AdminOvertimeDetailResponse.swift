//
//  AdminOvertimeDetailResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/17/25.
//

import Foundation

struct AdminOvertimeDetailResponse: Codable {
    let message, status, requestedTime: String
    let payload: AdminOTItemPayload
}
