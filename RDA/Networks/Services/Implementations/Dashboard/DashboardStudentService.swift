import Foundation
class DashboardService: DashboardProtocol {
    static let shared = DashboardService()
    private init() {}
    
    func statistics() async throws -> AttendanceStudentStatisticsModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.attendanceStatistics, method: .GET, type: AttendanceStudentStatisticsModel.self, requiresAuth: true)
        return response
    }
    
    func getStandByInstructor(month: Int, year: Int, startDate: String, endDate: String, page: Int, size: Int) async throws -> StandbyInstructorResponse{
        
        let url = APIEndpoints.StandbyInstructor(month: month, year: year, startDate: startDate, endDate: endDate, page: page, size: size)
        let response = try await NetworkManager.shared.fetchData(from: url, method: .GET, type: StandbyInstructorResponse.self, requiresAuth: true)
        
        return response
    }

    func getStandByInstructorByID(instructorID: String) async throws -> InstructorResponse{
        let response = try await NetworkManager.shared.fetchData(from: "\(APIEndpoints.StandbyInstructorByID)/\(instructorID)", method: .GET, type: InstructorResponse.self, requiresAuth: true)
        return response
    }
//    func getStandByInstructorByID(instructorID: String) async throws -> StandbyInstructorResponse{
//        let response = try await NetworkManager.shared.fetchData(from: "\(APIEndpoints.StandbyInstructorByID)/\(instructorID)", method: .GET, type: StandbyInstructorResponse.self, requiresAuth: true)
//        return response
//    }
    func getStudentStatistic() async throws -> StudentStatisticModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.statistic, method: .GET, type: StudentStatisticModel.self, requiresAuth: true)
        return response
    }
    func checkin() async throws -> CheckinCheckoutModel{
        let response = try await NetworkManager.shared.postData(to: APIEndpoints.checkin, requiresAuth: true, type: CheckinCheckoutModel.self)
        return response
    }
    func checkout() async throws -> CheckinCheckoutModel{
        let response = try await NetworkManager.shared.postData(to: APIEndpoints.checkout, requiresAuth: true, type: CheckinCheckoutModel.self)
        return response
    }
    func getAttendanceToday() async throws -> CheckinCheckoutModel{
        return try await NetworkManager.shared
            .fetchData(
                from: APIEndpoints.getAttendanceToday,
                method: .GET,
                type: CheckinCheckoutModel.self,
                requiresAuth: true
            )
    }
}
