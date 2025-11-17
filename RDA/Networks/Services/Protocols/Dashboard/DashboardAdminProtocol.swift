
protocol DashboardAdminProtocol{
    func getAdminStatistic() async throws -> AdminStatisticModel
    func getTotayRequestPermission(page: Int, size: Int) async throws -> TodayRequestPerModelResponse
}
