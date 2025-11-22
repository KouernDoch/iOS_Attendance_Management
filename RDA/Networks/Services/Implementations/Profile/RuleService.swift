import Foundation
class RuleService: RuleProtocol{
    static let shared = RuleService()
    private init() {}
    func getAllRule(role: String) async throws -> RuleModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.getAllRule(role: role), method: .GET, type: RuleModel.self, requiresAuth: true)
        return response
    }
    func createRule(ruleRequest: RuleRequest) async throws -> CreateRuleResponse {
        let response = try await NetworkManager.shared.fetchData(from: "\(APIEndpoints.baseURL)/", method: .POST, type: CreateRuleResponse.self)
        return response
    }
}
