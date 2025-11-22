import Foundation

// MARK: - Welcome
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

struct CreateRuleResponse: Codable {
    let message, status, requestedTime: String?
    let payload: [GenerationModelPayload]?
}
