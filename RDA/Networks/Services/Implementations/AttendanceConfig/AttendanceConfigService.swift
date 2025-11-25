//
//  Untitled.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

class AttendanceConfigService: AttendanceConfigProtocol {
    static let shared = AttendanceConfigService()
    init() {}
    
    func getAttendanceConfig() async throws -> AttendanceConfigResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: AttendanceConfigEndPoint.getAttendanceConfig(),
            method: .GET,
            type: AttendanceConfigResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func createAttendanceConfig(requestBody: AttendanceConfigRequest) async throws -> AttendanceConfigResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: AttendanceConfigEndPoint.createAttendanceConfig(),
            method: .POST,
            type: AttendanceConfigResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
}
