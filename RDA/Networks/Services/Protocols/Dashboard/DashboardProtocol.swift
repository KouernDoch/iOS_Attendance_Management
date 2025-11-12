import Foundation
protocol DashboardProtocol {
    func statistics() async throws -> AttendanceStudentStatisticsModel
    func getStandByInstructor() async throws -> StandbyInstructorResponse
    func getStandByInstructorByID(instructorID: String) async throws -> InstructorResponse
    func getStudentStatistic() async throws -> StudentStatisticModel
    func checkin() async throws -> CheckinCheckoutModel
    func checkout() async throws -> CheckinCheckoutModel
}
