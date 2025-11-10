//
//  PermissionViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation
import Combine

class StaffPermissionViewModel : ObservableObject {
    @Published var permissionRequestList: StaffPermissionPayload?
    @Published var permissionResponse: StaffPermissionResponse?
    @Published var permissionDetailResponse: StaffPermissionDetailResponse?
    @Published var permissionResponseList: [Item] = []
    @Published var permissionDetail : StaffPermissionDetail?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    
    private let service = StaffPermissionService()
    private var cancellables = Set<AnyCancellable>()
    
   
    private var currentPage = 1
    private var canLoadMore = true
    private let pageSize = 10

    func getRequestPermission(page: String, size: String) {
        isLoading = true
        errorMessage = nil
        
        service.getAllOwnPermission(page: page, size: size)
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
    func updateRequestPermission(permissionId: String, categoryType: String, shiftType: ShiftType, permissionRequest: StaffPermissionRequest) {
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
    
    func deletePermission(permissionId: String) {
        isLoading = true
        errorMessage = nil
        deleteSuccessMessage = nil
        isDeleteSuccess = false
        
        service.deletePermissionRequest(permissionId: permissionId)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                
                if case let .failure(error) = completion {
                    print("❌ Error deleting permission: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] response in
                
                print("Delete response: \(response.message)")
                print("Status: \(response.status)")
                print("Time: \(response.requestedTime)")
                
                // Store the success message
                self?.deleteSuccessMessage = response.message
                self?.isDeleteSuccess = response.status == "OK"
            })
            .store(in: &cancellables)
    }
    
    
    func postRequestPermission(categoryType: String, shiftType: ShiftType, permissionRequest: StaffPermissionRequest) {
        isLoading = true
        errorMessage = nil
        
        service.createRequestPermission(categoryType: categoryType, shiftType: shiftType, permissionRequest: permissionRequest)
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

    
}
