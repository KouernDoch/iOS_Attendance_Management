import Foundation

protocol OvertimeProtocol{
    func getMyOvertime() async throws -> OvertimeResponse
}
