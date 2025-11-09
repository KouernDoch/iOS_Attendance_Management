//
//  StaffLeaveRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

struct StaffLeaveRequest: Codable {
    let startedDate, endedDate, reason: String
}
