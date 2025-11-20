//
//  AdminOvertimeService.swift
//  RDA
//
//  Created by Eang Kimlong on 11/17/25.
//

import Foundation
import Combine

class AdminOvertimeService {
    private let baseURL = APIEndpoints.baseURL
    private let cancellables = Set<AnyCancellable>()
    let token = Authentication.shared.getAccessToken()
    
    func getAllOvertimeRequest() -> AnyPublisher<AdminOvertimeResponse, Error> {
        guard let url = URL(string: "\(baseURL)/admin/standby-instructor/today-standby") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue(
            "Bearer \(token ?? "")",
            forHTTPHeaderField: "Authorization"
        )
        
        let jsonDecoder = JSONDecoder()
        
        return URLSession
            .shared
            .dataTaskPublisher(for: request)
            .tryMap{ result -> Data in
                guard let response = result.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                print("📡 Response status code: \(response.statusCode)")
                
                guard (200...299).contains(response.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                return result.data
            }
            .decode(type: AdminOvertimeResponse.self, decoder: jsonDecoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getAllStaffOvertimeRequest(
        month: Int? = nil,
        year: Int? = nil,
        startDate: String? = nil,
        endDate: String? = nil,
        status: String? = nil,
        isWeekday: Bool? = nil,
        page: Int? = nil,
        size: Int? = nil
    ) -> AnyPublisher<AdminOvertimeStaffResponse, Error> {

        var components = URLComponents(string: "\(baseURL)/standby-instructor/overtime/month")!

        
        components.queryItems = [
            month.map { URLQueryItem(name: "month", value: "\($0)") },
            year.map { URLQueryItem(name: "year", value: "\($0)") },
            startDate.map { URLQueryItem(name: "startDate", value: $0) },
            endDate.map { URLQueryItem(name: "endDate", value: $0) },
            status.map { URLQueryItem(name: "status", value: $0) },
            isWeekday.map { URLQueryItem(name: "isWeekday", value: $0 ? "true" : "false") },
            page.map { URLQueryItem(name: "page", value: "\($0)") },
            size.map { URLQueryItem(name: "size", value: "\($0)") }
        ]
        .compactMap { $0 } 
        .filter { !($0.value?.isEmpty ?? true) }

        guard let url = components.url else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("Bearer \(token ?? "")", forHTTPHeaderField: "Authorization")

        let jsonDecoder = JSONDecoder()

        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { result -> Data in
                guard let response = result.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                print("📡 Response status code: \(response.statusCode)")
                guard (200...299).contains(response.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                return result.data
            }
            .decode(type: AdminOvertimeStaffResponse.self, decoder: jsonDecoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    
    func getOvertimeByID(overtimeID: String) -> AnyPublisher<AdminOvertimeDetailResponse, Error> {
        guard let url = URL(string: "\(baseURL)/standby-instructor/\(overtimeID)") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue(
            "Bearer \(token ?? "")",
            forHTTPHeaderField: "Authorization"
        )
        
        let jsonDecoder = JSONDecoder()
        
        return URLSession
            .shared
            .dataTaskPublisher(for: request)
            .tryMap{ result -> Data in
                guard let response = result.response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                print("📡 Response status code: \(response.statusCode)")
                
                guard (200...299).contains(response.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                return result.data
            }
            .decode(type: AdminOvertimeDetailResponse.self, decoder: jsonDecoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    
    func updateOvertimeStatus(
        overtimeID: String,
        status: Status,
        responseDialog: AdminPermissionRequest
    ) -> AnyPublisher<AdminOvertimeDetailResponse, Error> {
        
        guard let url = URL(string: "\(baseURL)/admin/standby-instructor/\(overtimeID)/status?status=\(status.rawValue)") else {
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
            .decode(type: AdminOvertimeDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func updateStaffOvertimeStatus(
        overtimeID: String,
        status: Status,
        responseDialog: AdminPermissionRequest
    ) -> AnyPublisher<AdminOvertimeDetailResponse, Error> {
        
        guard let url = URL(string: "\(baseURL)/standby-instructor/instructor-overtime-standby/\(overtimeID)/status?status=\(status.rawValue)") else {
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
            .decode(type: AdminOvertimeDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
}
