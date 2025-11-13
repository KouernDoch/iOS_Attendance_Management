
import Foundation

protocol DashboardStaffProtocol {
    func getStaffStatistics() async throws -> StaffStatisticModel
}
