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
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    @Published var isPostSuccess: Bool = false
    
    private let service = StudentService()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var category: String = ""
    @Published var selectedDate: Date = Date()
    @Published var selectedCheckInTime: Date = Date()
    @Published var shiftType: ShiftType = .defaultValue
    @Published var briefReason: String = ""

    func getRequestPermission(month: String?) {
        isLoading = true
        errorMessage = nil
        
        service.getAllOwnPermission(page: 1, size: 10, month: month)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                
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
                    print("Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionDetailResponse in
                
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
                print("✅ Successfully get Permission data")
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
               // NativeAlertManager.shared.showSuccess(title: "Success", message: "\(permissionDetailResponse.message)")
                self?.isPostSuccess = true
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
                
                print("✅ Delete response: \(response.message)")
                print("📊 Status: \(response.status)")
                print("🕐 Time: \(response.requestedTime)")
                
                
                self?.deleteSuccessMessage = response.message
                self?.isDeleteSuccess = response.status == "OK"
            })
            .store(in: &cancellables)
    }
    
    
    func postRequestPermission(categoryType: String, shiftType: ShiftType, permissionRequest: PermissionRequest) {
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
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(permissionDetailResponse.message)")
                self?.isPostSuccess = true
            })
            .store(in: &cancellables)
    }
    
    //Validation
    
    func isValidDate(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let isToday = calendar.isDateInToday(date)
        let weekday = calendar.component(.weekday, from: date)
        let isWeekend = (weekday == 1 || weekday == 7)
        return isToday && !isWeekend
    }
        
    func isValidTime(_ date: Date) -> Bool {
        date > Date()
    }
        
    func isValidTimeMorning(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        guard date > now else { return false }
        let hour = calendar.component(.hour, from: date)
        // Must be at least 2 hours before 12 PM → 10 AM or earlier
        return hour <= 10
    }

    func isValidTimeAfterNoon(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        guard date > now else { return false }
        let hour = calendar.component(.hour, from: date)
        // Must be at least 2 hours before 5 PM → 3 PM or earlier
        return hour <= 15
    }
        
    func isReasonValid(_ reason: String) -> Bool {
        !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && reason.count <= 250
    }
        
    func isFormValid() -> Bool {
        return !category.isEmpty &&
        isValidDate(selectedDate) &&
        isValidTime(selectedCheckInTime) &&
        (isValidTimeMorning(selectedCheckInTime) || isValidTimeAfterNoon(selectedCheckInTime)) &&
        isReasonValid(briefReason)
    }

}
