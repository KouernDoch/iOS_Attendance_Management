import Foundation
class DashboardService: DashboardProtocol {
    static let shared = DashboardService()
    private init() {}
    
    func statistics() async throws -> AttendanceStudentStatisticsModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.attendanceStatistics, method: .GET, type: AttendanceStudentStatisticsModel.self, requiresAuth: true)
        return response
    }
    func getStandByInstructor() async throws -> StandbyInstructorResponse{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.StandbyInstructor, method: .GET, type: StandbyInstructorResponse.self, requiresAuth: true)
        return response
    }
    func getStandByInstructorByID(instructorID: String) async throws -> InstructorResponse{
        let response = try await NetworkManager.shared.fetchData(from: "\(APIEndpoints.StandbyInstructorByID)/\(instructorID)", method: .GET, type: InstructorResponse.self, requiresAuth: true)
        return response
    }
    func getStudentStatistic() async throws -> StudentStatisticModel{
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.studentStatistic, method: .GET, type: StudentStatisticModel.self, requiresAuth: true)
        return response
    }
}
