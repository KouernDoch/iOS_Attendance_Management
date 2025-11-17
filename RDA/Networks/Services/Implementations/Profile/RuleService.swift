import Foundation
class RuleService: RuleProtocol{
    static let shared = RuleService()
    private init() {}
    func getAllRule() async throws -> RuleModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.getAllRule(), method: .GET, type: RuleModel.self)
        return response
    }
}
