
import Foundation

// MARK: - Welcome
struct GetAllClassModel: Codable {
    let message, status, requestedTime: String
    let payload: [GetAllClassModelPayload]
}

// MARK: - Payload
struct GetAllClassModelPayload: Codable {
    let classID, className, courseLevel: String
    let isOpen: Bool
    let generation: Generation

    enum CodingKeys: String, CodingKey {
        case classID = "classId"
        case className, courseLevel, isOpen, generation
    }
}

// MARK: - Generation
struct Generation: Codable {
    let generationID, generationName, startAt, endAt: String
    let active: Bool

    enum CodingKeys: String, CodingKey {
        case generationID = "generationId"
        case generationName, startAt, endAt, active
    }
}
