import Foundation
struct RuleRequest{
    let generationID: String
    let ruleInfo: RuleModelRuleInfo
    let ruleType: String

    enum CodingKeys: String, CodingKey {
        case generationID = "generationId"
        case ruleInfo, ruleType
    }
}
