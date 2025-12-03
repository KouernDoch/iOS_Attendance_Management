import Foundation
protocol DashboardProtocol {
    func statistics() async throws -> AttendanceStudentStatisticsModel
//    func getStandByInstructor(month: Int, year: Int, page: Int, size: Int) async throws -> [StandbyInstructorItem]
    func getStandByInstructor(
        month: Int,
        year: Int,
        startDate: String,
        endDate: String,
        page: Int,
        size: Int
    ) async throws -> StandbyInstructorResponse
    func getStandByInstructorByID(instructorID: String) async throws -> InstructorResponse
//    func getStandByInstructorByID(instructorID: String) async throws -> StandByInstructorByIdResponse
    func getStudentStatistic() async throws -> StudentStatisticModel
    func checkin() async throws -> CheckinCheckoutModel
    func checkout() async throws -> CheckinCheckoutModel
}
