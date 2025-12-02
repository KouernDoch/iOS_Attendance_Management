//
//  OvertimeRequestRepository.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import Foundation

class OvertimeRequestRepository {
    static let shared = OvertimeRequestRepository()
    private let overtimeService: OvertimeProtocol
    
    init(overtimeService: OvertimeProtocol = OvertimeService.shared) {
        self.overtimeService = overtimeService
    }
    

    func getMyOvertime(page: Int, month: String?) async throws -> OvertimeResponse {
        return try await overtimeService.getMyOvertime(page: page, month: month)
    }
    

    func getOvertimeById(overtimeId: String) async throws -> OvertimeDetailPayload {
        let response = try await overtimeService.getOvertimeById(overtimeId: overtimeId)
        
        guard response.status == "OK" else {
            throw NSError(
                domain: "OvertimeRequestRepository",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: response.message]
            )
        }
        
        guard let payload = response.payload else {
            throw NSError(domain: "OvertimeRequestRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Overtime detail payload is nil"])
        }
        
        return payload
    }
    

    func createOvertime(requestBody: CreateOvertimeRequestResponse) async throws -> CreateOvertimeResponse {
        return try await overtimeService.createOvertime(requestBody: requestBody)
    }
    
    func updateOvertime(requestBody: UpdateOvertimeRequest, overtimeId: String) async throws -> UpdateOvertimeResponse {
        return try await overtimeService.updateOvertime(requestBody: requestBody, overtimeId: overtimeId)
    }
    
    func deleteOvertime(overtimeId: String) async throws -> DeleteOvertimeResponse {
        return try await overtimeService.deleteOvertime(overtimeId: overtimeId)
    }
}

