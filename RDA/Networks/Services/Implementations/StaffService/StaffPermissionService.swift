//
//  StaffPermissionService.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation
import Combine


class StaffPermissionService {
    //private let baseURL = URL(string: "http://96.9.81.187:9091/api/v1/permission/own/permission?page=1&size=10")!
    private let cancellables = Set<AnyCancellable>()
    let token = Authentication.shared.getAccessToken()
    var page: Int = 1
    var lastVisiblePage: Int = -1
    
    
//    func getAllOwnPermission(page: String, size: String) -> AnyPublisher<StaffPermissionResponse, Error> {
//        let url = URL(string: "\(APIEndpoints.baseURL)/permission/own/permission?page=\(page)&size=\(size)")!
//        var request = URLRequest(url: url)
//        request.httpMethod = "GET"
//        request.setValue("application/json", forHTTPHeaderField: "accept")
//        request.setValue(
//            "Bearer \(token ?? "")",
//            forHTTPHeaderField: "Authorization"
//        )
//        
//        let decoder = JSONDecoder()
//        
//        return URLSession.shared.dataTaskPublisher(for: request)
//            .tryMap { result -> Data in
//                guard let response = result.response as? HTTPURLResponse else {
//                    throw URLError(.badServerResponse)
//                }
//                
//                print("📡 Response status code: \(response.statusCode)")
//                
//                guard (200...299).contains(response.statusCode) else {
//                    // Print response for debugging
//                    if let jsonString = String(data: result.data, encoding: .utf8) {
//                        print("❌ Error response: \(jsonString)")
//                    }
//                    throw URLError(.badServerResponse)
//                }
//                
//                
////                if let jsonString = String(data: result.data, encoding: .utf8) {
////                    print("✅ Response data: \(jsonString)")
////                }
//                
//                return result.data
//            }
//            .decode(type: StaffPermissionResponse.self, decoder: decoder)
//            .receive(on: DispatchQueue.main)
//            .eraseToAnyPublisher()
//    }
    
    func getAllOwnPermission(page: Int, size: Int, month: String?) -> AnyPublisher<StaffPermissionResponse, Error> {
        let url = URL(string: "\(APIEndpoints.baseURL)/permission/my-permission?page=\(page)&size=\(size)&month=\(month ?? "")")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("Bearer \(token ?? "")", forHTTPHeaderField: "Authorization")
        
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
                
                return result.data
            }
            .decode(type: StaffPermissionResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getPermissionByID(permissionID: String) -> AnyPublisher<StaffPermissionDetailResponse, Error>  {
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
                
               

                
                return result.data
            }
            .decode(type: StaffPermissionDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    
    
    func editpermissionRequest(permissionId: String, categoryType: String, shiftType: ShiftType, permissionRequest: StaffPermissionRequest) -> AnyPublisher<StaffPermissionDetailResponse, Error> {

        guard var components = URLComponents(string: "\(APIEndpoints.baseURL)/permission/\(permissionId)") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        components.queryItems = [
            URLQueryItem(name: "categoryType", value: categoryType.uppercased().replacingOccurrences(of: " ", with: "_")),
            URLQueryItem(name: "shiftType", value: shiftType.rawValue.uppercased())
        ]
        
        guard let url = components.url else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("Bearer \(token ?? "")", forHTTPHeaderField: "Authorization")
        
        
        do {
            let jsonData = try JSONEncoder().encode(permissionRequest)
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
            .decode(type: StaffPermissionDetailResponse.self, decoder: decoder)
            .map { response in
                if response.status == "CREATED" {
                    NativeAlertManager.shared.showSuccess(
                        title: "Success",
                        message: "Leave request has been created!"
                    )
                }
                return response
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func deletePermissionRequest(permissionId: String) -> AnyPublisher<StaffPermissionDetailResponse, Error>{
        let url = URL(string: "\(APIEndpoints.baseURL)/permission/\(permissionId)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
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
            .decode(type: StaffPermissionDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    

    func createRequestPermission(categoryType: String, shiftType: ShiftType, permissionRequest: StaffPermissionRequest) -> AnyPublisher<StaffPermissionDetailResponse, Error> {

        guard var components = URLComponents(string: "\(APIEndpoints.baseURL)/permission") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        components.queryItems = [
            URLQueryItem(name: "categoryType", value: categoryType.uppercased().replacingOccurrences(of: " ", with: "_")),
            URLQueryItem(name: "shiftType", value: shiftType.rawValue.uppercased())
        ]
        
        guard let url = components.url else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("Bearer \(token ?? "")", forHTTPHeaderField: "Authorization")
        
        
        do {
            let jsonData = try JSONEncoder().encode(permissionRequest)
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
            .decode(type: StaffPermissionDetailResponse.self, decoder: decoder)
            .map { response in
                if response.status == "CREATED" {
                    NativeAlertManager.shared.showSuccess(
                        title: "Success",
                        message: "Leave request has been created!"
                    )
                }
                return response
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
