//
//  LeaveRequestService.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation
import Combine

class LeaveRequestService {
    private let baseURL = APIEndpoints.baseURL
    private let cancellables = Set<AnyCancellable>()
    let token = Authentication.shared.getAccessToken()
    
    func getAllOwnLeaveRequest(page: Int?, size: Int?, month: String?) -> AnyPublisher<StudentLeaveResponse, Error> {
        let url = URL(string: "\(baseURL)/leave/my-leave-request?page=\(page ?? 1)&size=\(size ?? 10)&month=\(month ?? "")")!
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
                
                
//                if let jsonString = String(data: result.data, encoding: .utf8) {
//                    print("✅ Response data: \(jsonString)")
//                }
                
                return result.data
            }
            .decode(type: StudentLeaveResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getAllLeaveRequestByID(leaveId: String) -> AnyPublisher<StudentLeaveResponseDetail, Error> {
        let url = URL(string: "\(baseURL)/leave/\(leaveId)")!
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
                
                
                return result.data
            }
            .decode(type: StudentLeaveResponseDetail.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func editLeaveRequest(leaveId: String,shiftType: ShiftType, leaveRequest: StudentLeaveRequest) -> AnyPublisher<StudentLeaveResponseDetail, Error> {

        guard var components = URLComponents(string: "\(baseURL)/leave/leave-request/\(leaveId)") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        components.queryItems = [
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
            let jsonData = try JSONEncoder().encode(leaveRequest)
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
            .decode(type: StudentLeaveResponseDetail.self, decoder: decoder)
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
    
    func createLeaveRequest(shiftType: ShiftType, leaveRequest: StudentLeaveRequest) -> AnyPublisher<StudentLeaveResponseDetail, Error> {

        guard var components = URLComponents(string: "\(baseURL)/leave/leave-request") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        components.queryItems = [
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
            let jsonData = try JSONEncoder().encode(leaveRequest)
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
                    
                    do {
                        let decoder = JSONDecoder()
                        let errorResp = try decoder.decode(ErrorResponse.self, from: result.data)
                        
                        let message = errorResp.errors.errorMessage
                        
                        print("❌ Error message: \(message)")
                        NativeAlertManager.shared.showError(title: "Error", message: message)
                        
                    } catch {
                        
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
            .decode(type: StudentLeaveResponseDetail.self, decoder: decoder)
            .map { response in
                if response.status == "CREATED" {
                    NativeAlertManager.shared.showSuccess(
                        title: "Success",
                        message: "Leave request has been created!"
                    )
                }
                return response
            }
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
    
    func deleteLeaveRequestByID(leaveId: String) -> AnyPublisher<DeleteResponse, Error> {
        let url = URL(string: "\(baseURL)/leave/leave-request/\(leaveId)")!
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
            .decode(type: DeleteResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}


