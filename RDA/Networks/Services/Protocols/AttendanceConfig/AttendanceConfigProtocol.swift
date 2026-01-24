//
//  AttendanceConfigProtocol.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

protocol AttendanceConfigProtocol {
    func getAttendanceConfig() async throws -> AttendanceConfigResponse
    func createAttendanceConfig(requestBody: AttendanceConfigRequest,isStaff: String) async throws -> AttendanceConfigResponse
}
