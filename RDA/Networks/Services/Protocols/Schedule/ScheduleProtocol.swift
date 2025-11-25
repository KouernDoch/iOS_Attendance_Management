import Foundation
protocol ScheduleProtocol{
    func getSchedule(
            page: Int,
            size: Int,
            month: Int?,
            year: Int?,
            startDate: String?,
            endDate: String?,
            status: String?,
            isWeekday: Bool?,
            direction: String
        ) async throws -> ScheduleResponse
}
