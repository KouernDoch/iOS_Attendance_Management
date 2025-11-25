//
//  AdminPermissionViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/9/25.
//

import Foundation
import Combine

class AdminPermissionViewModel : ObservableObject, AllowedAdminViewModel {
    @Published var adminPermissionResponse: AdminPermissionResponse?
    @Published var adminPermissionListResponse: [ItemAdmin] = []
    @Published var adminPermissionDetailResponse: AdminPermissionDetail?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    @Published var isUpdateStatusSuccess: Bool = false
    
    private let service = AdminPermissionService()
    private var cancellables = Set<AnyCancellable>()
    

    func getRequestPermission(roleType: String? = nil, requestDate: String?, statusType: String?, categoryType: String?) {
        isLoading = true
        errorMessage = nil
        
        service.getAllPermissionRequest(page:1, size:10, roleType: roleType, requestDate: requestDate, statusType: statusType, categoryType: categoryType)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                //print("✅ Successfully fetched \(permissionResponse.payload.items.count) items")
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
                //print("✅ Successfully  \(permissionResponse.message)")
                NativeAlertManager.shared.showSuccess(title: "Success", message: "\(permissionResponse.message)")
                if(permissionResponse.status == "OK"){
                    self?.isUpdateStatusSuccess = true
                }
                self?.adminPermissionDetailResponse = permissionResponse.payload
            })
            .store(in: &cancellables)
    }
    func resetUpdateSuccess() {
        isUpdateStatusSuccess = false
    }
    
}
