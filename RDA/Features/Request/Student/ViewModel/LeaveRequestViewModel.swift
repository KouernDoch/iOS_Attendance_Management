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
    @Published var leaveDetailResponse: StudentLeaveResponseDetail?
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

   
    func shouldLoadMore(currentItem item: StudentLeaveitem) -> Bool {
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
                    print("❌ Error fetching Leave Request: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] leaveRequestResponse in
                print("✅ Successfully fetched leave by Id")
                self?.leaveRequestDetailResponse = leaveRequestResponse.payload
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
                print("Delete Success:\(deleteResponse.message)")
                self?.isPostSuccess = true
                self?.deleteSuccessMessage = deleteResponse
            })
            .store(in: &cancellables)
    }
    
    func postLeaveRequest(shiftType: ShiftType, leaveRequest: StudentLeaveRequest) {
        isLoading = true
        errorMessage = nil
        errorResponse = nil
        
        service.createLeaveRequest(shiftType: shiftType, leaveRequest: leaveRequest)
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
                print("This is \(leaveDetailResponse.status)")
                self?.leaveRequestDetailResponse = leaveDetailResponse.payload
                self?.leaveDetailResponse = leaveDetailResponse
                print("This is it ke mk hx", leaveDetailResponse.status)
                self?.isPostSuccess = true
            })
            .store(in: &cancellables)
    }

    func updateLeaveRequest(leaveId: String, shiftType: ShiftType, leaveRequest: StudentLeaveRequest) {
        isLoading = true
        errorMessage = nil
        errorResponse = nil
        
        service.editLeaveRequest(leaveId: leaveId, shiftType: shiftType, leaveRequest: leaveRequest)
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
                print("This is \(leaveDetailResponse.status)")
                
                if leaveDetailResponse.status == "OK"{
                    self?.leaveRequestDetailResponse = leaveDetailResponse.payload
                    self?.leaveDetailResponse = leaveDetailResponse
                   
                    self?.isPostSuccess = true
                }
                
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

