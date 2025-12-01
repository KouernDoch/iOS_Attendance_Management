import Foundation
class RuleService: RuleProtocol{
    static let shared = RuleService()
    private init() {}
    func getAllRule(role: String, page: Int) async throws -> RuleModel {
        let response = try await NetworkManager.shared.fetchData(from: APIEndpoints.getAllRule(role: role, page: page), method: .GET, type: RuleModel.self, requiresAuth: true)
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
    func deleteRule(ruleId: String) async throws -> DeleteRuleResponse {
        let response = try await NetworkManager.shared.deleteData(
            to: APIEndpoints.deleteRule(ruleId: ruleId),
            requiresAuth: true,
            type: DeleteRuleResponse.self
        )
        return response
    }
}
