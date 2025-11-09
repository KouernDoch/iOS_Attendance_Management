//
//  StudentLeaveRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//
import Foundation

struct StudentLeaveRequest: Codable {
    let startedDate, endedDate, reason: String
}
