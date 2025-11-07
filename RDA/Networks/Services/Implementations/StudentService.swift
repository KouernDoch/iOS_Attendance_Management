//
//  StudentService.swift
//  RDA
//
//  Created by Eang Kimlong on 10/23/25.
//

import Foundation
import Combine

class StudentService {
    private let baseURL = URL(string: "http://96.9.81.187:9091/api/v1/permission/own/permission?page=1&size=10")!
    private let cancellables = Set<AnyCancellable>()
    let token = Authentication.shared.getAccessToken()
    func getAllOwnPermission() -> AnyPublisher<PermissionResponse, Error> {
        let url = URL(string: "\(APIEndpoints.baseURL)/permission/own/permission?page=1&size=10")!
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
                    // Print response for debugging
                    if let jsonString = String(data: result.data, encoding: .utf8) {
                        print("❌ Error response: \(jsonString)")
                    }
                    throw URLError(.badServerResponse)
                }
                
                // Print successful response for debugging
                if let jsonString = String(data: result.data, encoding: .utf8) {
                    print("✅ Response data: \(jsonString)")
                }
                
                return result.data
            }
            .decode(type: PermissionResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getPermissionByID(permissionID: String) -> AnyPublisher<PermissionDetailResponse, Error>  {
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
                    
                    if let jsonString = String(data: result.data, encoding: .utf8) {
                        print("❌ Error response: \(jsonString)")
                    }
                    throw URLError(.badServerResponse)
                }
                
               
                if let jsonString = String(data: result.data, encoding: .utf8) {
                    print("✅ Response data: \(jsonString)")
                }
                
                return result.data
            }
            .decode(type: PermissionDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func createRequestPermission(permissionRequest: PermissionRequest, token: String) -> AnyPublisher<PermissionResponse ,Error>{
        var requestURL = URLRequest(url: baseURL)
        requestURL.httpMethod = "POST"
        requestURL.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestURL.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        requestURL.httpBody = try? JSONEncoder().encode(permissionRequest)
        
        return URLSession.shared.dataTaskPublisher(for: requestURL)
            .map(\.data)
            .decode(type: PermissionResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    
    func editpermissionRequest(permissionId: String, categoryType: String, shiftType: ShiftType, permissionRequest: PermissionRequest) -> AnyPublisher<PermissionDetailResponse ,Error>{
        guard var components = URLComponents(string: "\(baseURL)/permission/\(permissionId)") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        components.queryItems = [
            URLQueryItem(name: "categoryType", value: categoryType),
            URLQueryItem(name: "shiftType", value: shiftType.rawValue)
        ]
        
        guard let url = components.url else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token ?? "")", forHTTPHeaderField: "Authorization")
        do {
            let jsonData = try JSONEncoder().encode(permissionRequest)
            request.httpBody = jsonData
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
                    if let jsonString = String(data: result.data, encoding: .utf8) {
                        print("❌ Error response: \(jsonString)")
                    }
                    throw URLError(.badServerResponse)
                }
                
                if let jsonString = String(data: result.data, encoding: .utf8) {
                    print("✅ Response data: \(jsonString)")
                }
                
                return result.data
            }
            .decode(type: PermissionDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
