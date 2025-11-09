import Foundation
protocol DashboardProtocol {
    func statistics() async throws -> AttendanceStudentStatisticsModel
}
