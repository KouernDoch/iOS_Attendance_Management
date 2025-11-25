import Foundation

class OvertimeService: OvertimeProtocol {

    static let shared = OvertimeService()
    init() {}
    
    func getMyOvertime(page: Int,month: String?) async throws -> OvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.overtimeMyOvertime(page: page,month: month),
            method: .GET,
            type: OvertimeResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func getOvertimeById(overtimeId: String) async throws -> OvertimeDetailResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.overtimeById(overtimeId: overtimeId),
            method: .GET,
            type: OvertimeDetailResponse.self,
            requiresAuth: true
        )
        return response
    }
    
    func createOvertime(requestBody: CreateOvertimeRequestResponse) async throws -> CreateOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.createOvertime(),
            method: .POST,
            type: CreateOvertimeResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
    
    func updateOvertime(requestBody: UpdateOvertimeRequest, overtimeId: String) async throws -> UpdateOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.updateOvertime(overtimeId: overtimeId),
            method: .PUT,
            type: UpdateOvertimeResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
    
    func deleteOvertime(overtimeId: String) async throws -> DeleteOvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(
            from: RequestEndPoint.deleteOvertime(overtimeId: overtimeId),
            method: .DELETE,
            type: DeleteOvertimeResponse.self,
            requiresAuth: true
        )
        return response
    }
    
}
