import Foundation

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

enum HTTPMethod: String {
    case GET, POST, PUT, PATCH, DELETE
}

final class NetworkManager {
    static let shared = NetworkManager()
    private init() {}

    func fetchData<T: Decodable>(
        from urlString: String,
        method: HTTPMethod?,
        type: T.Type,
        requiresAuth: Bool = false,
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method?.rawValue ?? "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        
        if requiresAuth, let token = Authentication.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200..<300:
            if data.isEmpty {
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

    func postData<T: Encodable, U: Decodable>(
        to urlString: String,
        body: T,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .POST, type: type, body: body)
    }
    func deleteData<T: Encodable, U: Decodable>(
        to urlString: String,
        body: T,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .DELETE, type: type, body: body)
    }
    func putData<T: Encodable, U: Decodable>(
        to urlString: String,
        body: T,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .PUT, type: type, body: body)
    }
    func patchData<T: Encodable, U: Decodable>(
        to urlString: String,
        body: T,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .PATCH, type: type, body: body)
    }
}

// MARK: - Helper EmptyResponse (for endpoints returning no content)
//struct EmptyResponse: Decodable {}
