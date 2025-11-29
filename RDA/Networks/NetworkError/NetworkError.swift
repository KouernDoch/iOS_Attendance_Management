import Foundation
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case decodingError
    case noInternetConnection
    case custom(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .invalidResponse:
            return "Invalid response from server."
        case .unauthorized:
            return "Unauthorized access."
        case .decodingError:
            return "Failed to decode data."
        case .noInternetConnection:
            return "No internet connection. Please check your network settings and try again."
        case .custom(let message):
            return message
        }
    }
}
