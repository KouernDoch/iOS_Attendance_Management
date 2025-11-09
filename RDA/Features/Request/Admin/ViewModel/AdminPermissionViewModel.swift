//
//  AdminPermissionViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/9/25.
//

import Foundation
import Combine

class AdminPermissionViewModel : ObservableObject {
    @Published var adminPermissionResponse: AdminPermissionResponse?
    @Published var adminPermissionListResponse: [ItemAdmin] = []
    @Published var adminPermissionDetailResponse: AdminPermissionDetail?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    
    private let service = AdminPermissionService()
    private var cancellables = Set<AnyCancellable>()
    

    func getRequestPermission() {
        isLoading = true
        errorMessage = nil
        
        service.getAllPermissionRequest()
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                print("✅ Successfully fetched \(permissionResponse.payload.items.count) items")
                self?.adminPermissionResponse = permissionResponse
                self?.adminPermissionListResponse = permissionResponse.payload.items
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
                self?.adminPermissionDetailResponse = permissionDetailResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func updateStatus(permissionId: String, statusType: Status, responseDialog: AdminPermissionRequest){
        isLoading = true
        errorMessage = nil
        
        service.updatePermissionStatus(permissionId: permissionId, statusType: statusType, responseDialog: responseDialog)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                print("✅ Successfully  \(permissionResponse.message)")
                self?.adminPermissionDetailResponse = permissionResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func temporaryFilter(role: String?, status: Status?, date: String?) {
        // Start with the original data from adminPermissionResponse
        guard let allPermissions = adminPermissionResponse?.payload.items else {
            adminPermissionListResponse = []
            return
        }
        
        // Apply filters
        let filtered = allPermissions.filter { item in
            var isMatch = true
            
            // Filter by role
            if let role = role, !role.isEmpty {
                isMatch = isMatch && (item.appUser.userInfo.role.lowercased() == role.lowercased())
            }
            
            // Filter by status
            if let status = status {
                isMatch = isMatch && (item.status == status)
            }
            
            // Filter by date
            if let date = date, !date.isEmpty {
                isMatch = isMatch && (item.requestDate.formattedDate() == date.formattedDate())
            }
            
            return isMatch
        }
        
        // Update the list with filtered results
        self.adminPermissionListResponse = filtered
    }
    
}
