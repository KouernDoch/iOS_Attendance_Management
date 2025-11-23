import Foundation
protocol ScheduleProtocol{
    func getSchedule() async throws -> ScheduleAdminModel
}
