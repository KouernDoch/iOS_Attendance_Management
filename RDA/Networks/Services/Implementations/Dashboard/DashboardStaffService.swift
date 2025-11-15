

class DashboardStaffService: DashboardStaffProtocol {
    static let shared = DashboardStaffService()
    private init() {}
    
    func getStaffStatistics() async throws -> StaffStatisticModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.statistic, method: .GET, type: StaffStatisticModel.self, requiresAuth: true)
        return response
    }
}
