
protocol DashboardAdminProtocol{
    func getAdminStatistic(classId: String?, url: String?) async throws -> AdminStatisticModel
    func getTotayRequestPermission(page: Int, size: Int) async throws -> TodayRequestPerModelResponse
    func getAllClass() async throws -> GetAllClassModel
}
