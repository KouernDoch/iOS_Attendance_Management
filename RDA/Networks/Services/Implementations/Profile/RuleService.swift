import Foundation
class RuleService: RuleProtocol{
    static let shared = RuleService()
    private init() {}
    func getAllRule(role: String) async throws -> RuleModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.getAllRule(role: role), method: .GET, type: RuleModel.self, requiresAuth: true)
        return response
    }
    func createRule(ruleRequest: RuleRequest, ruleFor: String?) async throws -> CreateRuleResponse {
        let response = try await NetworkManager.shared.postData(
            to: APIEndpoints.createRule(ruleFor: ruleFor ?? ""),
            body: ruleRequest,
            requiresAuth: true,
            type: CreateRuleResponse.self
        )
        return response
    }
}
