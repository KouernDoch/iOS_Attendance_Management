import Foundation
import UIKit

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
final class NetworkManager {
    static let shared = NetworkManager()
    private let networkMonitor = NetworkMonitor.shared
    
    
    private let timeout: TimeInterval = 30
    
    private init() {}
    
    private func checkInternetConnection() throws {
        guard networkMonitor.isConnected else {
            throw NetworkError.noInternetConnection
        }
    }
    
    func fetchData<T: Decodable>(
        from urlString: String,
        method: HTTPMethod?,
        type: T.Type,
        requiresAuth: Bool = false,
        body: Encodable? = nil
    ) async throws -> T {
        
        try checkInternetConnection()
        
        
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
        
        do {
            
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            debugLog("Status code: \(httpResponse.statusCode)")
            
            switch httpResponse.statusCode {
            case 200..<300:
                if data.isEmpty {
                    throw NetworkError.invalidResponse
                }
                do {
                   
                    return try JSONDecoder().decode(T.self, from: data)
                }catch let error as DecodingError {
                    switch error {
                    case .typeMismatch(let type, let context):
                        debugLog("Type mismatch for \(type): \(context.debugDescription)")
                    case .keyNotFound(let key, let context):
                        debugLog("Missing key \(key): \(context.debugDescription)")
                    case .valueNotFound(let value, let context):
                        debugLog("Missing value \(value): \(context.debugDescription)")
                    default:
                        debugLog("Decoding error: \(error.localizedDescription)")
                    }
                    throw NetworkError.decodingError
                }
            case 401:
                if let apiError = try? JSONDecoder().decode(ApiErrorResponse.self, from: data) {
                    throw NetworkError.custom(apiError.localizedDescription)
                } else {
                    throw NetworkError.unauthorized
                }
            case 409...599:
                NativeAlertManager.shared.showError(
                    title: "Server Update.",
                    message: "Our server is currently being updated. This may take a short moment. Thank you for your patience."
                )
                throw NetworkError.custom("Server update.")
            default:
                debugLog("Unhandled status code: \(httpResponse.statusCode)")
                if let apiError = try? JSONDecoder().decode(ApiErrorResponse.self, from: data) {
                    throw NetworkError.custom(apiError.localizedDescription)
                } else {
                    throw NetworkError.invalidResponse
                }
            }
        }catch let error as URLError {
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost:
                throw NetworkError.noInternetConnection
            case .timedOut:
                throw NetworkError.custom("Request timed out. Please try again.")
            case .cannotFindHost, .cannotConnectToHost:
                throw NetworkError.custom("Unable to connect to server.")
            default:
                throw NetworkError.custom(error.localizedDescription)
            }
        }
    }
    
    func postData<U: Decodable>(
        to urlString: String,
        body: Encodable? = nil,
        requiresAuth: Bool? = false,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .POST, type: type, requiresAuth: requiresAuth ?? false, body: body)
    }
    func deleteData<U: Decodable>(
        to urlString: String,
        body: Encodable? = nil,
        requiresAuth: Bool? = false,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .DELETE, type: type, requiresAuth: requiresAuth ?? false, body: body)
    }
    func putData<U: Decodable>(
        to urlString: String,
        body: Encodable? = nil,
        requiresAuth: Bool? = false,
        type: U.Type
    ) async throws -> U {
        try await fetchData(from: urlString, method: .PUT, type: type, requiresAuth: requiresAuth ?? false, body: body)
    }
    func patchData<U: Decodable>(
        to urlString: String,
        body: Encodable? = nil,
        requiresAuth: Bool?,
        type: U.Type,
    ) async throws -> U {
        try await fetchData(from: urlString, method: .PATCH, type: type, requiresAuth: requiresAuth ?? false, body: body)
    }
    func uploadFile<T: Decodable>(
        to urlString: String,
        image: UIImage,
        type: T.Type,
        requiresAuth: Bool = false
    ) async throws -> T {
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NetworkError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if requiresAuth, let token = Authentication.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"profile.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200..<300:
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingError
            }
            
        case 401:
            throw NetworkError.unauthorized
            
        default:
            if let apiError = try? JSONDecoder().decode(ApiErrorResponse.self, from: data) {
                throw NetworkError.custom(apiError.localizedDescription)
            } else {
                throw NetworkError.invalidResponse
            }
        }
    }
    func downloadFile(
        from urlString: String,
        requiresAuth: Bool = false
    ) async throws -> (data: Data, filename: String) {
        
        try checkInternetConnection()
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        if requiresAuth, let token = Authentication.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            debugLog("Download status code: \(httpResponse.statusCode)")
            
            switch httpResponse.statusCode {
            case 200..<300:
                var filename = "attendance_export.xlsx"
                if let contentDisposition = httpResponse.value(forHTTPHeaderField: "Content-Disposition") {
                    if let filenameRange = contentDisposition.range(of: "filename=") {
                        let filenameStart = contentDisposition.index(filenameRange.upperBound, offsetBy: 0)
                        let extractedFilename = String(contentDisposition[filenameStart...])
                            .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                        if !extractedFilename.isEmpty {
                            filename = extractedFilename
                        }
                    }
                }
                return (data, filename)
                
            case 401:
                throw NetworkError.unauthorized
                
            case 409...599:
                NativeAlertManager.shared.showError(
                    title: "Server Update.",
                    message: "Our server is currently being updated. This may take a short moment. Thank you for your patience."
                )
                throw NetworkError.custom("Server update.")
                
            default:
                throw NetworkError.invalidResponse
            }
        } catch let error as URLError {
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost:
                throw NetworkError.noInternetConnection
            case .timedOut:
                throw NetworkError.custom("Request timed out. Please try again.")
            case .cannotFindHost, .cannotConnectToHost:
                throw NetworkError.custom("Unable to connect to server.")
            default:
                throw NetworkError.custom(error.localizedDescription)
            }
        }
    }
    
    private func debugLog(_ message: String) {
        #if DEBUG
        print("[NetworkManager] \(message)")
        #endif
    }
}

// MARK: - Helper EmptyResponse (for endpoints returning no content)
//struct EmptyResponse: Decodable {}
import Network

class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published var isConnected: Bool = true
    @Published var connectionType: ConnectionType = .unknown
    
    enum ConnectionType {
        case wifi
        case cellular
        case ethernet
        case unknown
    }
    
    private init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.connectionType = self?.getConnectionType(path) ?? .unknown
            }
        }
        monitor.start(queue: queue)
    }
    
    func stopMonitoring() {
        monitor.cancel()
    }
    
    private func getConnectionType(_ path: NWPath) -> ConnectionType {
        if path.usesInterfaceType(.wifi) {
            return .wifi
        } else if path.usesInterfaceType(.cellular) {
            return .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            return .ethernet
        }
        return .unknown
    }
}

