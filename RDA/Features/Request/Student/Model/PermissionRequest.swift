//
//  PermissionRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 10/23/25.
//

import Foundation
struct PermissionRequest : Codable {
    let requestDate: String?
    let leaveTime: String?
    let arriveTime: String?
    let reason: String?
}
