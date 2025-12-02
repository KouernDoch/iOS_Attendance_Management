import Foundation
//
//// MARK: - Welcome
struct GenerationModel: Codable {
    let message, status, requestedTime: String
    let payload: [GenerationModelPayload]
}

// MARK: - Payload
struct GenerationModelPayload: Codable {
    let generationID, generationName, startAt, endAt: String
    let active: Bool

    enum CodingKeys: String, CodingKey {
        case generationID = "generationId"
        case generationName, startAt, endAt, active
    }
}


// MARK: - CreateRuleResponse
struct CreateRuleResponse: Codable {
    let message: String?
    let status: String?
    let requestedTime: String?
    let payload: CreateRulePayload?
}

// MARK: - CreateRulePayload
struct CreateRulePayload: Codable {
    let ruleId: String?
    let generationId: String?
    let ruleInfo: RuleModelRuleInfo?
    let ruleType: String?
    let createdAt: String?
    let updatedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case ruleId
        case generationId
        case ruleInfo
        case ruleType
        case createdAt
        case updatedAt
    }
}

// MARK: - DeleteRuleResponse
struct DeleteRuleResponse: Codable {
    let message: String?
    let status: String?
    let requestedTime: String?
}

// MARK: - UpdateRuleResponse
struct UpdateRuleResponse: Codable {
    let message: String?
    let status: String?
    let requestedTime: String?
    let payload: CreateRulePayload?
}
