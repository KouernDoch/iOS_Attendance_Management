//
//  StudentViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 10/23/25.
//

import Foundation
import Combine

class PermissionViewModel : ObservableObject {
    @Published var permissionRequestList: PermissionPayload?
    @Published var permissionResponse: PermissionResponse?
    @Published var permissionDetailResponse: PermissionDetailResponse?
    @Published var permissionResponseList: [Item] = []
    @Published var permissionDetail : PermissionDetail?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    private let service = StudentService()
    private var cancellables = Set<AnyCancellable>()
    

    func getRequestPermission() {
        isLoading = true
        errorMessage = nil
        
        service.getAllOwnPermission()
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                print("✅ Successfully fetched \(permissionResponse.payload.items.count) items")
                self?.permissionResponse = permissionResponse
                self?.permissionResponseList = permissionResponse.payload.items
            })
            .store(in: &cancellables)
    }
    func getRequestPermissionByID(perimissionID: String) {
        isLoading = true
        errorMessage = nil
        
        service.getPermissionByID(permissionID: perimissionID)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionDetailResponse in
                print("✅ Successfully fetched \(permissionDetailResponse) items")
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
            })
            .store(in: &cancellables)
    }
    func updateRequestPermission(permissionId: String, categoryType: String, shiftType: ShiftType, permissionRequest: PermissionRequest) {
        isLoading = true
        errorMessage = nil
        
        service.editpermissionRequest(permissionId: permissionId, categoryType: categoryType, shiftType: shiftType, permissionRequest: permissionRequest)
            .sink(receiveCompletion: {
                [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error updating permission: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionDetailResponse in
                print("✅ Successfully fetched \(permissionDetailResponse) items")
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
            })
            .store(in: &cancellables)
    }
//    func postRequestPermission(/*requestDate: String?, leaveTime: String?, arriveTime: String?, reason: String?*/){
//        //let newRequestPermission = PermissionRequest(requestDate: requestDate, leaveTime: leaveTime, arriveTime: arriveTime, reason: reason)
//        let newRequestPermission = PermissionRequest(requestDate: "2025-10-27", leaveTime: "10:30", arriveTime: "14:30", reason: "hekekke")
//        let token = "eyJhbGciOiJIUzUxMiJ9.eyJ1aWQiOiI5MWE2YTE1OC0zMDhlLTQwYTAtOTMzZC0zOTg4YThhOGM5YTMiLCJzdWIiOiJ0cmFAZ21haWwuY29tIiwiaWF0IjoxNzYxMjAxOTUyLCJleHAiOjE3NjEyMDkxNTJ9.Y5wbB8Z8G93XPGERfUQesnNumQGvd2sEMu5xBwCsow7xup4O0WsowUlgqb6K2Z9ghRnZlHWPIM4-NZGMPPB6Pg"
//        service.createRequestPermission(permissionRequest: newRequestPermission, token: token)
//            .sink(receiveCompletion: { completion in
//                if case let .failure(error) = completion {
//                    self.errorMessage = error.localizedDescription
//                }
//            }, receiveValue: { permissionRequest in
//                self.permissionRequestList = permissionRequest.payload
//            })
//            .store(in: &cancellables)
//    }
    
    
    // Mock Data
    
}
