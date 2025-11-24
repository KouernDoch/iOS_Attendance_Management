//
//  StaffOvertimeService.swift
//  RDA
//
//  Created by So Chetra on 17/11/25.
//

class StaffOvertimeService: StaffOvertimeProtocol {
    
    static let shared = StaffOvertimeService()
    init() {}
    
    func getStaffOvertime(page: Int,month: String?) async throws -> StaffOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.staffMyOvertime(page: page,month: month),
            method: .GET,
            type: StaffOvertimeResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func getStaffOvertimeById(staffId: String) async throws -> StaffOvertimeDetailResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.staffOvertimeById(staffId: staffId),
            method: .GET,
            type: StaffOvertimeDetailResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func createStaffOvertime(requestBody: CreateStaffOvertimeRequest) async throws -> CreateStaffOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.createStaffOvertime(),
            method: .POST,
            type: CreateStaffOvertimeResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
    
    func updateStaffOvertime(requestBody: UpdateStaffOvertimeRequest, staffId: String) async throws -> UpdateStaffOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.updateStaffOvertime(staffId: staffId),
            method: .PUT,
            type: UpdateStaffOvertimeResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
    
    func deleteStaffOvertimeById(staffId: String) async throws -> DeleteStaffOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.deleteStaffOvertime(staffId: staffId),
            method: .DELETE,
            type: DeleteStaffOvertimeResponse.self,
            requiresAuth: true
        )
        return response
    }
}
