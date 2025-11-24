//
//  AdminPermissionService.swift
//  RDA
//
//  Created by Eang Kimlong on 11/9/25.
//
import Foundation
import Combine

class AdminPermissionService {
    private let baseURL = APIEndpoints.baseURL
    private let cancellables = Set<AnyCancellable>()
    let token = Authentication.shared.getAccessToken()
    
    func getAllPermissionRequest(roleType: String?, requestDate: String?, statusType: String?, categoryType: String? ) -> AnyPublisher<AdminPermissionResponse, Error> {
       
        guard var components = URLComponents(string: "\(baseURL)/admin/filter/permission") else {
                return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
            }
            
            
        components.queryItems = [
            roleType.map { URLQueryItem(name: "roleType", value: $0) },
            requestDate.map { URLQueryItem(name: "request-date", value: $0) },
            statusType.map { URLQueryItem(name: "statusType", value: $0) },
            categoryType.map { URLQueryItem(name: "categoryType", value: $0) },
        ].compactMap { $0 }.filter { !($0.value?.isEmpty ?? true) }
       
        guard let url = components.url else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue(
            "Bearer \(token ?? "")",
            forHTTPHeaderField: "Authorization"
        )

        let decoder = JSONDecoder()

        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { result -> Data in
                guard let response = result.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }

                print("📡 Response status code: \(response.statusCode)")

                guard (200...299).contains(response.statusCode) else {
                    if let jsonString = String(data: result.data, encoding: .utf8) {
                        print("❌ Error response: \(jsonString)")
                    }
                    throw URLError(.badServerResponse)
                }

                
//                if let jsonString = String(data: result.data, encoding: .utf8) {
//                    print("✅ Response data: \(jsonString)")
//                }

                return result.data
            }
            .decode(type: AdminPermissionResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getPermissionByID(permissionID: String) -> AnyPublisher<AdminPermissionDetailResponse, Error>  {
        let url = URL(string: "\(APIEndpoints.baseURL)/permission/\(permissionID)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue(
            "Bearer \(token ?? "")",
            forHTTPHeaderField: "Authorization"
        )
        
        let decoder = JSONDecoder()
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { result -> Data in
                guard let response = result.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                print("📡 Response status code: \(response.statusCode)")
                
                guard (200...299).contains(response.statusCode) else {
                    
//                    if let jsonString = String(data: result.data, encoding: .utf8) {
//                        print("❌ Error response: \(jsonString)")
//                    }
                    throw URLError(.badServerResponse)
                }
                
               
//                if let jsonString = String(data: result.data, encoding: .utf8) {
//                    print("✅ Response data: \(jsonString)")
//                }
                
                return result.data
            }
            .decode(type: AdminPermissionDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func updatePermissionStatus(
        permissionId: String,
        statusType: Status,
        responseDialog: AdminPermissionRequest
    ) -> AnyPublisher<AdminPermissionDetailResponse, Error> {
        
        guard let url = URL(string: "\(baseURL)/admin/permission/\(permissionId)/status?statusType=\(statusType.rawValue)") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        
        
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token ?? "")", forHTTPHeaderField: "Authorization")
        
        // ✅ Encode body
        do {
            let jsonData = try JSONEncoder().encode(responseDialog)
            request.httpBody = jsonData
            
            
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("📤 Request body: \(jsonString)")
            }
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        let decoder = JSONDecoder()
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { result -> Data in
                guard let response = result.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                print("📡 Response status code: \(response.statusCode)")
                
                guard (200...299).contains(response.statusCode) else {
                    // Try to decode the error JSON
                    do {
                        let decoder = JSONDecoder()
                        let errorResp = try decoder.decode(ErrorResponse.self, from: result.data)
                        // Extract just the user-friendly message
                        let message = errorResp.errors.errorMessage
                        
                        print("❌ Error message: \(message)")
                        NativeAlertManager.shared.showError(title: "Error", message: message)
                        
                    } catch {
                        // If decoding fails, fallback to showing the full JSON for debugging
                        if let jsonString = String(data: result.data, encoding: .utf8) {
                            print("❌ Error response (undecodable): \(jsonString)")
                            NativeAlertManager.shared.showError(title: "Error", message: jsonString)
                        } else {
                            NativeAlertManager.shared.showError(title: "Error", message: "Unknown error")
                        }
                    }
                    
                    throw URLError(.badServerResponse)
                }
                
                return result.data
            }
            .decode(type: AdminPermissionDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

}
