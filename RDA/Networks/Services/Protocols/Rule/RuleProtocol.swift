import Foundation
protocol RuleProtocol{
    func getAllRule(role: String, page: Int) async throws -> RuleModel
    func createRule(ruleRequest: RuleRequest, ruleFor: String?) async throws -> CreateRuleResponse
    func deleteRule(ruleId: String) async throws -> DeleteRuleResponse
    func updateRule(ruleId: String, updateRuleRequest: UpdateRuleRequest, ruleFor: String) async throws -> UpdateRuleResponse
    
}
