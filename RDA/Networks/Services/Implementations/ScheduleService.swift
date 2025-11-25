import Foundation

class ScheduleService: ScheduleProtocol{
    static let shared = ScheduleService()
    private init() {}
    func getSchedule(
        page: Int,
        size: Int = 10,
        month: Int? = nil,
        year: Int? = nil,
        startDate: String? = nil,
        endDate: String? = nil,
        status: String? = nil,
        isWeekday: Bool? = nil,
        direction: String = "ASC"
    ) async throws -> ScheduleResponse {
        let endpoint = APIEndpoints.getSchedule(
            page: page,
            size: size,
            month: month,
            year: year,
            startDate: startDate,
            endDate: endDate,
            status: status,
            isWeekday: isWeekday,
            direction: direction
        )
        
        
        let response = try await NetworkManager.shared.fetchData(
            from: endpoint,
            method: .GET,
            type: ScheduleResponse.self,
            requiresAuth: true
        )
        
        return response
    }
}
