//
//  AdminLeaveRequestViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/12/25.
//

import Foundation
import Combine

class AdminLeaveRequestViewModel : ObservableObject, AllowedAdminViewModel {
    @Published var adminLeaveRequestResponse: AdminLeaveRequestResponse?
    @Published var adminLeaveRequestListResponse: [AdminLeaveRequestPayload] = []
//    @Published var adminPermissionDetailResponse: AdminPermissionDetail?
    @Published var adminLeaveDetailResponse: AdminLeaveDetailPayload?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    @Published var isUpdateSuccess: Bool = false
    
    private let service = AdminLeaveRequestService()
    private var cancellables = Set<AnyCancellable>()
    

    func getAllRequestLeave(roleType: String?, startDate: String?, endDate: String? = nil, classId: String? = nil, shiftType: String? = nil) {
        isLoading = true
        errorMessage = nil
        
        service.getAllPermissionRequest(roleType: roleType, startDate: startDate, endDate: endDate, classId: classId, shiftType: shiftType)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                print("✅ Successfully fetched \(permissionResponse.payload.count) items")
                self?.adminLeaveRequestResponse = permissionResponse
                self?.adminLeaveRequestListResponse = permissionResponse.payload
            })
            .store(in: &cancellables)
    }
    func getRequestLeaveByID(leaveID: String) {
        isLoading = true
        errorMessage = nil
        
        service.getLeaveRequestByID(leaveID: leaveID)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching Leave request: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("✅ Successfully fetched \(leaveDetailResponse) items")
                self?.adminLeaveDetailResponse = leaveDetailResponse.payload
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
                if(permissionResponse.status == "OK"){
                    self?.isUpdateSuccess = true
                }
                self?.adminLeaveDetailResponse = permissionResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func resetUpdateSuccess() {
        isUpdateSuccess = false
    }
    
}
