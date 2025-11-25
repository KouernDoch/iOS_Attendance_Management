//
//  AdminLeaveRequestService.swift
//  RDA
//
//  Created by Eang Kimlong on 11/12/25.
//


import Foundation
import Combine

class AdminLeaveRequestService {
    private let baseURL = APIEndpoints.baseURL
    private let cancellables = Set<AnyCancellable>()
    let token = Authentication.shared.getAccessToken()
    
    func getAllPermissionRequest(roleType: String?, startDate: String?, endDate: String?, classId: String?, shiftType: String?) -> AnyPublisher<AdminLeaveRequestResponse, Error> {
       
        guard var components = URLComponents(string: "\(baseURL)/admin/leave") else {
                return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
            }
            
            
        components.queryItems = [
            roleType.map { URLQueryItem(name: "roleType", value: $0) },
            startDate.map { URLQueryItem(name: "startDate", value: $0) },
            endDate.map { URLQueryItem(name: "endDate", value: $0) },
            classId.map { URLQueryItem(name: "classId", value: $0) },
            shiftType.map { URLQueryItem(name: "shiftType", value: $0) }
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

//                // Debug successful response
//                if let jsonString = String(data: result.data, encoding: .utf8) {
//                    print("✅ Response data: \(jsonString)")
//                }

                return result.data
            }
            .decode(type: AdminLeaveRequestResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    
//    func getAllPermissionRequest(page: Int?, size: Int?,roleType: String?, startDate: String?, endDate: String?, classId: String?, shiftType: String?) -> AnyPublisher<AdminLeaveRequestResponse, Error> {
    //
    //        guard var components = URLComponents(string: "\(baseURL)/admin/leave/pagination") else {
    //                return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
    //            }
    //
    //
    //        components.queryItems = [
    //                URLQueryItem(name: "page", value: "\(page ?? 0)"),
    //                URLQueryItem(name: "size", value: "\(size ?? 10)"),
    //                roleType.map { URLQueryItem(name: "roleType", value: $0) },
    //                startDate.map { URLQueryItem(name: "startDate", value: $0) },
    //                endDate.map { URLQueryItem(name: "endDate", value: $0) },
    //                classId.map { URLQueryItem(name: "classId", value: $0) },
    //                shiftType.map { URLQueryItem(name: "shiftType", value: $0) }
    //            ].compactMap { $0 }.filter { !($0.value?.isEmpty ?? true) }
    //
    //        guard let url = components.url else {
    //            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
    //        }
    //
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
    //                    if let jsonString = String(data: result.data, encoding: .utf8) {
    //                        print("❌ Error response: \(jsonString)")
    //                    }
    //                    throw URLError(.badServerResponse)
    //                }
    //
    ////                // Debug successful response
    ////                if let jsonString = String(data: result.data, encoding: .utf8) {
    ////                    print("✅ Response data: \(jsonString)")
    ////                }
    //
    //                return result.data
    //            }
    //            .decode(type: AdminLeaveRequestResponse.self, decoder: decoder)
    //            .receive(on: DispatchQueue.main)
    //            .eraseToAnyPublisher()
    //    }
    
    func getLeaveRequestByID(leaveID: String) -> AnyPublisher<AdminLeaveDetailResponse, Error>  {
        let url = URL(string: "\(APIEndpoints.baseURL)/leave/\(leaveID)")!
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
            .decode(type: AdminLeaveDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func updatePermissionStatus(
        permissionId: String,
        statusType: Status,
        responseDialog: AdminPermissionRequest
    ) -> AnyPublisher<AdminLeaveDetailResponse, Error> {
        // ✅ Build URL with query param
        guard let url = URL(string: "\(baseURL)/admin/leave/\(permissionId)/status?statusType=\(statusType.rawValue)") else {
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
            .decode(type: AdminLeaveDetailResponse.self, decoder: decoder)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

}
