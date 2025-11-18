//
//  NotificationStatusResponse.swift
//  RDA
//
//  Created by MacBook on 11/18/25.
//
import SwiftUI

struct NotificationStatusResponse: Codable {
    let message: String
    let status: String
    let requestedTime: String
}
