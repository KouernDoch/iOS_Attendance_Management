
class DashboardAdminService: DashboardAdminProtocol {
    static let shared = DashboardAdminService()
    public init() {}
    
    func getAdminStatistic() async throws -> AdminStatisticModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.statistic, method: .GET, type: AdminStatisticModel.self, requiresAuth: true)
        return response
    }
    
    func getTotayRequestPermission(page: Int, size: Int) async throws -> TodayRequestPerModelResponse {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.totayRequestPermission(page: page, size: size), method: .GET, type: TodayRequestPerModelResponse.self, requiresAuth: true)
        return response
    }
    
    func getAllClass() async throws -> GetAllClassModel{
        let responce = try await NetworkManager.shared.fetchData(from: APIEndpoints.getAllClass(), method: .GET, type: GetAllClassModel.self, requiresAuth: true)
        return responce
    }
}
