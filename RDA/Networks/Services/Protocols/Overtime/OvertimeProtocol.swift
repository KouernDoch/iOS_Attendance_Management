import Foundation

protocol OvertimeProtocol{
    func getMyOvertime() async throws -> OvertimeResponse
    func getOvertimeById(overtimeId: String) async throws -> OvertimeDetailResponse
    func createOvertime(requestBody: CreateOvertimeRequestResponse) async throws -> CreateOvertimeResponse
    func updateOvertime(requestBody: UpdateOvertimeRequest,overtimeId: String) async throws -> UpdateOvertimeResponse
    func deleteOvertime(overtimeId: String) async throws -> DeleteOvertimeResponse
}
