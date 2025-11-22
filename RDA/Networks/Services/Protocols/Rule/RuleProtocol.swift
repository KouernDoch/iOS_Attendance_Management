import Foundation
protocol RuleProtocol{
    func getAllRule(role: String) async throws -> RuleModel
    func createRule(ruleRequest: RuleRequest) async throws -> CreateRuleResponse
}
