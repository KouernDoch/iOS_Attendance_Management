
class DashboardAdminService: DashboardAdminProtocol {
    static let shared = DashboardAdminService()
    public init() {}
    
    func getAdminStatistic() async throws -> AdminStatisticModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.statistic, method: .GET, type: AdminStatisticModel.self, requiresAuth: true)
        return response
    }
}
