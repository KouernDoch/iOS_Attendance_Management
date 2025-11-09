//
//  LeaveRequestViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation
import Combine
class StaffLeaveRequestViewModel: ObservableObject {
    @Published var leaveRequestResponse: StaffLeaveResponse?
    @Published var leaveRequestListResponse: [StaffLeavePayload] = []
    @Published var leaveRequestDetailResponse: StaffLeavePayload? = nil
    
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: DeleteResponse?
    @Published var isDeleteSuccess = false
    
    
    private let service = StaffLeaveRequestService()
    private var cancellables = Set<AnyCancellable>()
    
    func getAllLeaveRequest() {
        isLoading = true
        service.getAllOwnLeaveRequest()
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                print("✅ Successfully fetched \(leaveRequestResponse.payload.count) items")
                self?.leaveRequestResponse = leaveRequestResponse
                self?.leaveRequestListResponse = leaveRequestResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func getLeaveRequestById(leaveId: String) {
        isLoading = true
        service.getAllLeaveRequestByID(leaveId: leaveId )
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                print("✅ Successfully fetched \(leaveRequestResponse.payload) items")
                self?.leaveRequestDetailResponse = leaveRequestResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func updateLeaveRequest(leaveId: String, categoryType: String, shiftType: ShiftType, leaveRequest: StaffLeaveRequest) {
        isLoading = true
        errorMessage = nil
        
        service.editLeaveRequest(leaveId: leaveId, categoryType: categoryType , shiftType: shiftType, leaveRequest: leaveRequest)
            .sink(receiveCompletion: {
                [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error updating permission: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("\(leaveDetailResponse.message)")
                self?.leaveRequestDetailResponse = leaveDetailResponse.payload
//                self?.permissionDetail = permissionDetailResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func postLeaveRequest(categoryType: String, shiftType: ShiftType, leaveRequest: StaffLeaveRequest) {
        isLoading = true
        errorMessage = nil
        
        service.createLeaveRequest(categoryType: categoryType ,shiftType: shiftType, leaveRequest: leaveRequest)
            .sink(receiveCompletion: {
                [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error updating permission: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("\(leaveDetailResponse.message)")
                self?.leaveRequestDetailResponse = leaveDetailResponse.payload
//                self?.permissionDetail = permissionDetailResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func deleteLeaveRequestById(leaveId: String) {
        isLoading = true
        service.deleteLeaveRequestByID(leaveId: leaveId )
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] deleteResponse in
                print("\(deleteResponse.message)")
                self?.deleteSuccessMessage = deleteResponse
            })
            .store(in: &cancellables)
    }
}
