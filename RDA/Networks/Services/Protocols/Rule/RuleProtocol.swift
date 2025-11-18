import Foundation
protocol RuleProtocol{
    func getAllRule(role: String) async throws -> RuleModel
}
