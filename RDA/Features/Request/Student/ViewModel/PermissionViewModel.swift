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
    
    
    @Published var isLoadingMore: Bool = false
    private var currentPage: Int = 1
    private var pageSize: Int = 5
    private var totalPages: Int = 1
    private var canLoadMore: Bool = true
    private var isCurrentlyLoadingMore: Bool = false

    @Published var errorResponse: ErrorResponse?
    @Published var deletePermissionResponse : PermissionDeleteResponse?
    
    func getRequestPermission(month: String?) {
        currentPage = 1
        canLoadMore = true
        isCurrentlyLoadingMore = false
        isLoadingMore = false
        permissionResponseList = []

        isLoading = true
        errorMessage = nil

        service.getAllOwnPermission(page: currentPage, size: pageSize, month: month)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false

                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                guard let self = self else { return }

                print("✅ Successfully fetched first page of permissions")

                self.permissionResponse = permissionResponse
                self.permissionResponseList = permissionResponse.payload.items

                // Pagination info
                self.totalPages = permissionResponse.payload.pagination.totalPages
                self.canLoadMore = self.currentPage < self.totalPages

                print("📄 Page \(self.currentPage)/\(self.totalPages)")
            })
            .store(in: &cancellables)
    }

    func loadMorePermissions(month: String?) {
        guard canLoadMore,
              !isCurrentlyLoadingMore,
              !isLoading else {
            print("⚠️ Cannot load more permissions: canLoadMore=\(canLoadMore), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore)")
            return
        }

        isCurrentlyLoadingMore = true
        isLoadingMore = true
        currentPage += 1

        print("📥 Loading permissions page \(currentPage)...")

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }

            self.service.getAllOwnPermission(page: self.currentPage, size: self.pageSize, month: month)
                .receive(on: DispatchQueue.main)
                .sink(receiveCompletion: { [weak self] completion in
                    guard let self = self else { return }

                    self.isLoadingMore = false
                    self.isCurrentlyLoadingMore = false

                    if case let .failure(error) = completion {
                        print("❌ Error loading more permissions: \(error)")
                        self.errorMessage = error.localizedDescription
                        self.currentPage -= 1
                    }
                }, receiveValue: { [weak self] permissionResponse in
                    guard let self = self else { return }

                    print("✅ Loaded \(permissionResponse.payload.items.count) more permissions")

                    self.permissionResponseList.append(contentsOf: permissionResponse.payload.items)

                    self.totalPages = permissionResponse.payload.pagination.totalPages
                    self.canLoadMore = self.currentPage < self.totalPages

                    print("📄 Page \(self.currentPage)/\(self.totalPages), Total items: \(self.permissionResponseList.count)")
                })
                .store(in: &self.cancellables)
        }
    }

    func shouldLoadMorePermissions(currentItem item: Item) -> Bool {
        guard let lastItem = permissionResponseList.last else { return false }
        return item.permissionID == lastItem.permissionID && canLoadMore
    }

    
    func refresh() {
        getRequestPermission(month: "")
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
                
                //self?.permissionDetailResponse = permissionDetailResponse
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
                
                print("✅ Delete response: \(response.message)")
                print("📊 Status: \(response.status)")
                print("🕐 Time: \(response.requestedTime)")
                
                self?.deletePermissionResponse = response
                self?.isPostSuccess = true
                
            })
            .store(in: &cancellables)
    }
    
    
    func postRequestPermission(categoryType: String, shiftType: ShiftType, permissionRequest: PermissionRequest) {
        isLoading = true
        errorMessage = nil
        errorResponse = nil
        
        service.createRequestPermission(categoryType: categoryType, shiftType: shiftType, permissionRequest: permissionRequest)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error creating permission: \(error)")
                    
                    switch error {
                    case .serverError(let errorResponse):
                        self?.errorResponse = errorResponse
                        self?.errorMessage = errorResponse.errors.errorMessage
                        
                    case .networkError(let networkError):
                        self?.errorMessage = networkError.localizedDescription
                        
                    case .decodingError:
                        self?.errorMessage = "Failed to decode response"
                        
                    case .unknown:
                        self?.errorMessage = "An unknown error occurred"
                    }
                }
            }, receiveValue: { [weak self] permissionDetailResponse in
                print("✅ Successfully post permission request")
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
                self?.isPostSuccess = true
            })
            .store(in: &cancellables)
    }

    func updateRequestPermission(permissionId: String, categoryType: String, shiftType: ShiftType, permissionRequest: PermissionRequest) {
        isLoading = true
        errorMessage = nil
        errorResponse = nil
        
        service.editpermissionRequest(permissionId: permissionId, categoryType: categoryType, shiftType: shiftType, permissionRequest: permissionRequest)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error updating permission: \(error)")
                    
                    switch error {
                    case .serverError(let errorResponse):
                        self?.errorResponse = errorResponse
                        self?.errorMessage = errorResponse.errors.errorMessage
                        
                    case .networkError(let networkError):
                        self?.errorMessage = networkError.localizedDescription
                        
                    case .decodingError:
                        self?.errorMessage = "Failed to decode response"
                        
                    case .unknown:
                        self?.errorMessage = "An unknown error occurred"
                    }
                }
            }, receiveValue: { [weak self] permissionDetailResponse in
                print("✅ Successfully update permission")
                //if permissionDetailResponse.status == "OK"
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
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
        let calendar = Calendar.current
        
        // Get time components from the selected time
        let selectedTimeComponents = calendar.dateComponents([.hour, .minute], from: date)
        
        // Get time components from current time
        let currentTimeComponents = calendar.dateComponents([.hour, .minute], from: Date())
        
        guard let selectedHour = selectedTimeComponents.hour,
              let selectedMinute = selectedTimeComponents.minute,
              let currentHour = currentTimeComponents.hour,
              let currentMinute = currentTimeComponents.minute else {
            return false
        }
        
        // Convert to minutes for easier comparison
        let selectedTotalMinutes = selectedHour * 60 + selectedMinute
        let currentTotalMinutes = currentHour * 60 + currentMinute
        
        // Check if selected time is after current time
        return selectedTotalMinutes > currentTotalMinutes
    }
        
    func isValidTimeMorning(_ date: Date) -> Bool {
        let calendar = Calendar.current
        
        // Combine selected date with selected time
        let selectedDateTime = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: date)
        
        var combinedComponents = selectedDateTime
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        
        guard let fullDateTime = calendar.date(from: combinedComponents) else { return false }
        
        // Must be in the future
        let now = Date()
        guard fullDateTime > now else { return false }
        
        // Get noon (12 PM) on the selected date
        var noonComponents = selectedDateTime
        noonComponents.hour = 12
        noonComponents.minute = 0
        guard let noon = calendar.date(from: noonComponents) else { return false }
        
        // Must be at least 2 hours before noon (10 AM or earlier)
        let twoHoursBeforeNoon = calendar.date(byAdding: .hour, value: -2, to: noon)!
        
        return fullDateTime <= twoHoursBeforeNoon
    }

    func isValidTimeAfterNoon(_ date: Date) -> Bool {
        let calendar = Calendar.current
        
        // Combine selected date with selected time
        let selectedDateTime = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: date)
        
        var combinedComponents = selectedDateTime
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        
        guard let fullDateTime = calendar.date(from: combinedComponents) else { return false }
        
        // Must be in the future
        let now = Date()
        guard fullDateTime > now else { return false }
        
        // Get 12 PM on the selected date
        var noonComponents = selectedDateTime
        noonComponents.hour = 12
        noonComponents.minute = 0
        guard let noon = calendar.date(from: noonComponents) else { return false }
        
        // Get 5 PM on the selected date
        var fivePMComponents = selectedDateTime
        fivePMComponents.hour = 17
        fivePMComponents.minute = 0
        guard let fivePM = calendar.date(from: fivePMComponents) else { return false }
        
        // Must be at least 2 hours before 5 PM (3 PM or earlier)
        let twoHoursBeforeFivePM = calendar.date(byAdding: .hour, value: -2, to: fivePM)!
        
        // Must be between 12 PM and 3 PM
        return fullDateTime >= noon && fullDateTime <= twoHoursBeforeFivePM
    }
        
    func isReasonValid(_ reason: String) -> Bool {
        !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && reason.count <= 250
    }
        
    func isFormValid() -> Bool {

        if category == "Leave Early" {
            return !category.isEmpty &&
                   isValidDate(selectedDate) &&
                   isReasonValid(briefReason)
        }

        let isValidShiftTime: Bool

        if shiftType == .morning {
            isValidShiftTime = isValidTimeMorning(selectedCheckInTime)
        } else if shiftType == .afternoon {
            isValidShiftTime = isValidTimeAfterNoon(selectedCheckInTime)
        } else {
            isValidShiftTime = false
        }

        return !category.isEmpty &&
               isValidDate(selectedDate) &&
               isValidShiftTime &&
               isReasonValid(briefReason)
    }
}
