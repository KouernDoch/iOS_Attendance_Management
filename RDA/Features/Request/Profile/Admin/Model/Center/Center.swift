
import Foundation

// MARK: - Welcome
struct CenterResponse: Codable {
    let message, status, requestedTime: String
    let payload: CenterResponsePayload?
}

// MARK: - Payload
struct CenterResponsePayload: Codable {
    let centerID, centerName, centerAddress: String
    let longitude, latitude: Double?
    let radius, createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case centerID = "centerId"
        case centerName, centerAddress, longitude, latitude, radius, createdAt, updatedAt
    }
}

import Foundation

// MARK: - Welcome
struct CenterRequest: Codable {
    let centerName, centerAddress: String
    let longitude, latitude: Double
    let radius: Int
}
