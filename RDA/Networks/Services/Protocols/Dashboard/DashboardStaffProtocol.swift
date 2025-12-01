
import Foundation

protocol DashboardStaffProtocol {
    func getStaffStatistics() async throws -> StaffStatisticModel
//    func updateCompleteOvertime(standByInstructorId: String) async throws -> StandByInstructorByIdResponse
//    func updateCompleteOvertime(requestBody: updateCompleteOvertime , standByInstructorId: String) async throws -> StandbyInstructorResponse
    func updateCompleteOvertime(requestBody: updateCompleteOvertime , standByInstructorId: String) async throws -> StandByInstructorByIdResponse
}
