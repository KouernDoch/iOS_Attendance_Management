

class DashboardStaffService: DashboardStaffProtocol {
    static let shared = DashboardStaffService()
    private init() {}
    
    func getStaffStatistics() async throws -> StaffStatisticModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.statistic, method: .GET, type: StaffStatisticModel.self, requiresAuth: true)
        return response
    }
    func updateCompleteOvertime(requestBody: updateCompleteOvertime , standByInstructorId: String) async throws -> StandByInstructorByIdResponse{
        let response = try await NetworkManager.shared.fetchData(
            from: APIEndpoints.updateCompleteOverTime(standByInstructorId: standByInstructorId),
            method: .PATCH,
            type: StandByInstructorByIdResponse.self,
            requiresAuth: true,
            body: requestBody
        )
        return response
    }
}
