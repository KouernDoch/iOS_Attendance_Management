import Foundation
class DashboardService: DashboardProtocol {
    static let shared = DashboardService()
    private init() {}
    
    func statistics() async throws -> AttendanceStudentStatisticsModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.attendanceStatistics, method: .GET, type: AttendanceStudentStatisticsModel.self, requiresAuth: true)
        return response
    }
}
