//import Foundation
//
//final class NetworkManager {
//    static let shared = NetworkManager()
//    private init() {}
//
//    // MARK: - GET Request (with optional JWT)
//    func fetchData<T: Decodable>(
//        from urlString: String,
//        type: T.Type,
//        requiresAuth: Bool = false
//) async throws -> T {
//        guard let url = URL(string: urlString) else
//            { throw NetworkError.invalidURL }
//        var request = URLRequest(url: url)
//        request.httpMethod = "GET"
//        if requiresAuth, let token = Authentication.shared.getAccessToken() {
//            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        }
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//
//        guard let httpResponse = response as? HTTPURLResponse else {
//            throw NetworkError.invalidResponse
//        }
//
//        if httpResponse.statusCode == 401 {
//            throw NetworkError.unauthorized
//        }
//
//        guard 200..<300 ~= httpResponse.statusCode else {
//            throw NetworkError.invalidResponse
//        }
//
//        return try JSONDecoder().decode(T.self, from: data)
//    }
//
//    func postData<T: Encodable, U: Decodable>(to urlString: String, method: HTTPMethod?, body: T, type: U.Type) async throws -> U {
//        guard let url = URL(string: urlString) else { throw NetworkError.invalidURL }
//
//        var request = URLRequest(url: url)
//        request.httpMethod = method?.rawValue ?? "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        request.httpBody = try JSONEncoder().encode(body)
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//        guard let httpResponse = response as? HTTPURLResponse,
//              200..<300 ~= httpResponse.statusCode else {
//            throw NetworkError.invalidResponse
//        }
//        return try JSONDecoder().decode(U.self, from: data)
//    }
//}
//enum HTTPMethod: String {
//    case GET, POST, PUT, DELETE
//}
import Foundation

// MARK: - Models for API Responses
struct ApiSuccessResponse<T: Decodable>: Decodable {
    let message: String?
    let status: String?
    let requestedTime: String?
    let data: T?
}

struct ApiErrorResponse: Decodable, Error {
    let errorDate: String?
    let success: Bool?
    let errors: ErrorDetail?
    
    struct ErrorDetail: Decodable {
        let code: Int?
        let type: String?
        let errorMessage: String?
        let path: String?
        let timestamp: String?
    }
    
    var localizedDescription: String {
        errors?.errorMessage ?? "Unknown error occurred"
    }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case GET, POST, PUT, DELETE
}

// MARK: - Network Manager
final class NetworkManager {
    static let shared = NetworkManager()
    private init() {}

    // MARK: - General Fetch Request
    func fetchData<T: Decodable>(
        from urlString: String,
        type: T.Type,
        method: HTTPMethod,
        requiresAuth: Bool = false,
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Attach body if provided
        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        // Attach token if needed
        if requiresAuth, let token = Authentication.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200..<300:
            // Try decoding to your expected type (T)
            if data.isEmpty {
                // In case of 204 No Content
                if let empty = EmptyResponse() as? T {
                    return empty
                }
                throw NetworkError.invalidResponse
            }
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingError
            }

        case 401:
            throw NetworkError.unauthorized

        default:
            // Try decode custom API error
            if let apiError = try? JSONDecoder().decode(ApiErrorResponse.self, from: data) {
                throw NetworkError.custom(apiError.localizedDescription)
            } else {
                throw NetworkError.invalidResponse
            }
        }
    }

    // MARK: - POST Shortcut (for cleaner calls)
    func postData<T: Encodable, U: Decodable>(
        to urlString: String,
        body: T,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, type: type, method: .POST, body: body)
    }
}

// MARK: - Helper EmptyResponse (for endpoints returning no content)
//struct EmptyResponse: Decodable {}
