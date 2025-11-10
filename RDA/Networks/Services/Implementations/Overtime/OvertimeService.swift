import Foundation
class OvertimeService: OvertimeProtocol {
    static let shared = OvertimeService()
    init() {}
    
    func getMyOvertime() async throws -> OvertimeResponse {
        let response = try await NetworkManager.shared.fetchData(from: RequestEndPoint.overtimeMyOvertime, method: .GET, type: OvertimeResponse.self,requiresAuth: true)
        return response
    }
}
