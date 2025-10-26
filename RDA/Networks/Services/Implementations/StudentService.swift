//
//  StudentService.swift
//  RDA
//
//  Created by Eang Kimlong on 10/23/25.
//

import Foundation
import Combine

class StudentService {
    private let baseURL = URL(string: "http://96.9.81.187:9091/api/v1/permission?categoryType=LATE&shiftType=AFTERNOON")!
    private let cancellables = Set<AnyCancellable>()
    
    func getAllOwnPermission() -> AnyPublisher<PermissionResponse, Error>{
        URLSession.shared.dataTaskPublisher(for: baseURL)
            .map(\.data)
            .decode(type: PermissionResponse.self, decoder: JSONDecoder())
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
