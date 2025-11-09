//
//  StaffPermisionResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation

struct StaffPermissionResponse : Codable {
    let message, status, requestedTime: String
    let payload: StaffPermissionPayload
}

struct StaffPermissionPayload : Codable {
    let items: [Item]
    let pagination: Pagination
}
