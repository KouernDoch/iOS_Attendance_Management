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
    @Published var leaveRequestListResponse: [StaffLeaveitem] = []
    @Published var leaveRequestDetailResponse: StaffLeaveDetailPayload?
    
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: DeleteResponse?
    @Published var isDeleteSuccess = false
    @Published var isPostSuccess: Bool = false
    
    private let service = StaffLeaveRequestService()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var startDate  = Date()
    @Published var endDate = Date()
    @Published var shiftType: ShiftType = .defaultValue
    @Published var briefReason: String = ""
    @Published var category: String = ""
    @Published var postResponse : StaffLeaveResponseDetail?
    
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
                print("✅ Successfully fetched leave request items")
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
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                print("✅ Successfully get leave request detail")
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
                self?.postResponse = leaveDetailResponse
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(leaveDetailResponse.message)")
                self?.isPostSuccess = true
               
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
                    print("Error updating Leave: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("\(leaveDetailResponse.message)")
                self?.postResponse = leaveDetailResponse
                self?.leaveRequestDetailResponse = leaveDetailResponse.payload
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(leaveDetailResponse.message)")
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
                    print("❌ Error delete Leave: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] deleteResponse in
                print("\(deleteResponse.message)")
                self?.deleteSuccessMessage = deleteResponse
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(deleteResponse.message)")
                self?.isDeleteSuccess = true
               
            })
            .store(in: &cancellables)
    }
    
    func resetPostSuccess() {
        isPostSuccess = false
    }
    
    //Validation
    
    var isValid: Bool {
        return isStartBeforeOrEqualEnd &&
        !isWeekend(startDate) &&
        !isWeekend(endDate) &&
        (!briefReason.isEmpty && (briefReason.count >= 10 && briefReason.count <= 250)) &&
        shiftType != .defaultValue &&
        !category.isEmpty
    }

    var isStartBeforeOrEqualEnd: Bool {
        startDate <= endDate
    }

    func isWeekend(_ date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        return weekday == 1 || weekday == 7
    }
}
