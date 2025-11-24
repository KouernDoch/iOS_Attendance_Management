//
//  LeaveRequestViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation
import Combine
class LeaveRequestViewModel: ObservableObject {
    
    //Get All Leave Respone
    @Published var leaveRequestResponse: StudentLeaveResponse?
    @Published var leaveRequestListResponse: [StudentLeaveitem] = []
    
    //Get Leave By Id Response
    @Published var leaveRequestDetailResponse: StudentLeaveDetailPayload?
    //Message
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var isPostSuccess: Bool = false
        
    @Published var deleteSuccessMessage: DeleteResponse?
    @Published var isDeleteSuccess = false
    
    
    
    private let service = LeaveRequestService()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var startDate  = Date()
    @Published var endDate = Date()
    @Published var shiftType: ShiftType = .defaultValue
    @Published var briefReason: String = ""
    
    func getAllLeaveRequest(month: String?) {
        isLoading = true
        service.getAllOwnLeaveRequest(page: 1, size: 10, month: month)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                print("✅ Successfully leave request")
                self?.leaveRequestResponse = leaveRequestResponse
                self?.leaveRequestListResponse = leaveRequestResponse.payload.items
            })
            .store(in: &cancellables)
    }
    
    func getLeaveRequestById(leaveId: String) {
        isLoading = true
        service.getAllLeaveRequestByID(leaveId: leaveId )
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching Leave Request: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                print("✅ Successfully fetched leave by Id")
                self?.leaveRequestDetailResponse = leaveRequestResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func updateLeaveRequest(leaveId: String, shiftType: ShiftType, leaveRequest: StudentLeaveRequest) {
        isLoading = true
        errorMessage = nil
        
        service.editLeaveRequest(leaveId: leaveId, shiftType: shiftType, leaveRequest: leaveRequest)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error updating permission: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("\(leaveDetailResponse.message)")
                
                self?.leaveRequestDetailResponse = leaveDetailResponse.payload
//                self?.permissionDetail = permissionDetailResponse.payload
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(leaveDetailResponse.message)")
                self?.isPostSuccess = true
            })
            .store(in: &cancellables)
    }
    
    func postLeaveRequest(shiftType: ShiftType, leaveRequest: StudentLeaveRequest) {
        isLoading = true
        errorMessage = nil
        
        service.createLeaveRequest(shiftType: shiftType, leaveRequest: leaveRequest)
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
//                if leaveDetailResponse.status == "201" {
//                    NativeAlertManager.shared.showSuccess(title: "Success", message: "\(leaveDetailResponse.message)")
//                }
                self?.isPostSuccess = true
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
    
    
    //Validation
    
    
    
    var isValid: Bool {
        return isStartBeforeOrEqualEnd &&
        !isWeekend(startDate) &&
        !isWeekend(endDate) &&
        (!briefReason.isEmpty && (briefReason.count >= 10 && briefReason.count <= 250)) &&
        shiftType != .defaultValue
    }

    var isStartBeforeOrEqualEnd: Bool {
        startDate <= endDate
    }

    func isWeekend(_ date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        return weekday == 1 || weekday == 7
    }
}

