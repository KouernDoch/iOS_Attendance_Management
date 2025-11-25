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
    @Published var leaveDetailResponse : StaffLeaveResponseDetail?
    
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
    
    @Published var isLoadingMore: Bool = false
    private var currentPage: Int = 1
    private var pageSize: Int = 5
    private var totalPages: Int = 1
    private var canLoadMore: Bool = true
    private var isCurrentlyLoadingMore: Bool = false
    
    @Published var errorResponse: ErrorResponse?
    
    
    
    func getAllLeaveRequest(month: String?) {
        currentPage = 1
        canLoadMore = true
        isCurrentlyLoadingMore = false
        isLoadingMore = false
        leaveRequestListResponse = []

        isLoading = true
        errorMessage = nil

        
        service.getAllOwnLeaveRequest(page: currentPage, size: pageSize, month: month)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching leave requests: \(error)")
                    self?.errorMessage = error.localizedDescription
                    
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                guard let self = self else { return }
                print("✅ Successfully fetched leave request items")
                
                self.leaveRequestResponse = leaveRequestResponse
                self.leaveRequestListResponse = leaveRequestResponse.payload.items
                
                // Update pagination info
                self.totalPages = leaveRequestResponse.payload.pagination.totalPages
                self.canLoadMore = self.currentPage < self.totalPages
                
                print("📄 Page \(self.currentPage)/\(self.totalPages)")
            })
            .store(in: &cancellables)
    }

    func loadMoreLeaveRequests(month: String?) {
        guard canLoadMore, !isCurrentlyLoadingMore, !isLoading else {
            print("⚠️ Cannot load more: canLoadMore=\(canLoadMore), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore)")
            return
        }
        
        isCurrentlyLoadingMore = true
        isLoadingMore = true
        currentPage += 1
        
        print("📥 Loading page \(currentPage)...")
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }
            
            self.service.getAllOwnLeaveRequest(page: self.currentPage, size: self.pageSize, month: month)
                .sink(receiveCompletion: { [weak self] completion in
                    guard let self = self else { return }
                    self.isLoadingMore = false
                    self.isCurrentlyLoadingMore = false
                    
                    if case let .failure(error) = completion {
                        print("❌ Error loading more: \(error)")
                        self.errorMessage = error.localizedDescription
                        self.currentPage -= 1
                    }
                }, receiveValue: { [weak self] leaveRequestResponse in
                    guard let self = self else { return }
                    print("✅ Successfully loaded more items")
                    
                    self.leaveRequestListResponse.append(contentsOf: leaveRequestResponse.payload.items)
                    
                    self.totalPages = leaveRequestResponse.payload.pagination.totalPages
                    self.canLoadMore = self.currentPage < self.totalPages
                    
                    print("📄 Page \(self.currentPage)/\(self.totalPages), Total items: \(self.leaveRequestListResponse.count)")
                })
                .store(in: &self.cancellables)
        }
    }

   
    func shouldLoadMore(currentItem item: StaffLeaveitem) -> Bool {
        guard let lastItem = leaveRequestListResponse.last else { return false }
        return item.leaveID == lastItem.leaveID && canLoadMore  // Update property name
    }
    
    func refresh() {
        getAllLeaveRequest(month: "")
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
    

    
    func postLeaveRequest(categoryType: String, shiftType: ShiftType, leaveRequest: StaffLeaveRequest) {
        isLoading = true
        errorMessage = nil
        errorResponse = nil
        
        service.createLeaveRequest(categoryType: categoryType, shiftType: shiftType, leaveRequest: leaveRequest)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error creating Leave: \(error)")
                    
                    
                    switch error {
                    case .serverError(let errorResponse):
                        self?.errorResponse = errorResponse
                        self?.errorMessage = errorResponse.errors.errorMessage
                        
                    case .networkError(let networkError):
                        self?.errorMessage = networkError.localizedDescription
                        NativeAlertManager.shared.showError(
                            title: "Network Error",
                            message: networkError.localizedDescription
                        )
                        
                    case .decodingError(let decodingError):
                        self?.errorMessage = "Failed to decode response"
                       
                    case .unknown:
                        self?.errorMessage = "An unknown error occurred"
                        
                    }
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("\(leaveDetailResponse.message)")
                self?.postResponse = leaveDetailResponse
                self?.leaveDetailResponse = leaveDetailResponse
                self?.leaveRequestDetailResponse = leaveDetailResponse.payload
                self?.isPostSuccess = true
            })
            .store(in: &cancellables)
    }

    func updateLeaveRequest(leaveId: String, categoryType: String, shiftType: ShiftType, leaveRequest: StaffLeaveRequest) {
        isLoading = true
        errorMessage = nil
        errorResponse = nil
        
        service.editLeaveRequest(leaveId: leaveId, categoryType: categoryType, shiftType: shiftType, leaveRequest: leaveRequest)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("Error updating permission: \(error)")
                    
                    switch error {
                    case .serverError(let errorResponse):
                        self?.errorResponse = errorResponse
                        self?.errorMessage = errorResponse.errors.errorMessage
                        
                        NativeAlertManager.shared.showError(
                            title: "Error",
                            message: errorResponse.errors.errorMessage
                        )
                        
                    case .networkError(let networkError):
                        self?.errorMessage = networkError.localizedDescription
                        NativeAlertManager.shared.showError(
                            title: "Network Error",
                            message: networkError.localizedDescription
                        )
                        
                    case .decodingError:
                        self?.errorMessage = "Failed to decode response"
                        NativeAlertManager.shared.showError(
                            title: "Error",
                            message: "Failed to decode server response"
                        )
                        
                    case .unknown:
                        self?.errorMessage = "An unknown error occurred"
                        NativeAlertManager.shared.showError(
                            title: "Error",
                            message: "An unknown error occurred"
                        )
                    }
                }
            }, receiveValue: { [weak self] leaveDetailResponse in
                print("\(leaveDetailResponse.message)")
                print("Ts status:\(leaveDetailResponse.status)")

                if leaveDetailResponse.status == "OK"{
                    self?.leaveRequestDetailResponse = leaveDetailResponse.payload
                    self?.leaveDetailResponse = leaveDetailResponse
                    //self?.postResponse = leaveDetailResponse
                    self?.isPostSuccess = true
                }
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
