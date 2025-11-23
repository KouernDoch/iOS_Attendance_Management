import Foundation

class ScheduleService: ScheduleProtocol{
    static let shared = ScheduleService()
    private init() {}
    
    func getSchedule() async throws -> ScheduleAdminModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.getSchedule(), method: .GET, type: ScheduleAdminModel.self, requiresAuth: true)
        return response
    }
}
