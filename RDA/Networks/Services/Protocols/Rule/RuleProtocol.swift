import Foundation
protocol RuleProtocol{
    func getAllRule(role: String) async throws -> RuleModel
    func createRule(ruleRequest: RuleRequest, ruleFor: String?) async throws -> CreateRuleResponse
}
