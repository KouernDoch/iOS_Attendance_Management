
import Foundation

protocol StaffOvertimeProtocol{
    func getStaffOvertime(page: Int,month: String?) async throws -> StaffOvertimeResponse
    func getStaffOvertimeById(staffId: String) async throws -> StaffOvertimeDetailResponse
    func createStaffOvertime(requestBody: CreateStaffOvertimeRequest) async throws -> CreateStaffOvertimeResponse
    func updateStaffOvertime(requestBody: UpdateStaffOvertimeRequest, staffId: String) async throws -> UpdateStaffOvertimeResponse
    func deleteStaffOvertimeById(staffId: String) async throws -> DeleteStaffOvertimeResponse
}

