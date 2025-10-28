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
    
    func getAllOwnPermission() -> AnyPublisher<PermissionResponse, Error> {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue(
            "Bearer eyJhbGciOiJIUzUxMiJ9.eyJ1aWQiOiI5MWE2YTE1OC0zMDhlLTQwYTAtOTMzZC0zOTg4YThhOGM5YTMiLCJzdWIiOiJ0cmFAZ21haWwuY29tIiwiaWF0IjoxNzYxNTUxNjMzLCJleHAiOjE3NjE1NTg4MzN9.lj7vCUVTlpmtOvLxInLuZMl_atAAzPdxJXoGAw57dxxNiIf2FScNRpRT6OBYrhq2j2Q9PpUBvPyeYVI_gIsPPQ",
            forHTTPHeaderField: "Authorization"
        )
        
        let decoder = JSONDecoder()
        // Remove this line since we're using manual CodingKeys
        // decoder.keyDecodingStrategy = .convertFromSnakeCase
        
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
}
