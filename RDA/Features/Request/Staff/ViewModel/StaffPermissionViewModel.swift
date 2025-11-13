//
//  PermissionViewModel.swift
//  RDA
//
//  Created by Eang Kimlong on 11/8/25.
//

import Foundation
import Combine

class StaffPermissionViewModel : ObservableObject {
    @Published var permissionRequestList: StaffPermissionPayload?
    @Published var permissionResponse: StaffPermissionResponse?
    @Published var permissionDetailResponse: StaffPermissionDetailResponse?
    @Published var permissionResponseList: [Item] = []
    @Published var permissionDetail : StaffPermissionDetail?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    
    private let service = StaffPermissionService()
    private var cancellables = Set<AnyCancellable>()
    

    @Published var isLoadingMore: Bool = false
    private var currentPage: Int = 1
    private var pageSize: Int = 5
    private var totalPages: Int = 1
    private var canLoadMore: Bool = true
    private var isCurrentlyLoadingMore: Bool = false
        
    func getRequestPermission() {
        currentPage = 1
        permissionResponseList = []
        canLoadMore = true
        isCurrentlyLoadingMore = false
        
        isLoading = true
        errorMessage = nil
        
        service.getAllOwnPermission(page: currentPage, size: pageSize)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] permissionResponse in
                guard let self = self else { return }
                print("✅ Successfully fetched \(permissionResponse.payload.items.count) items")
                
                self.permissionResponse = permissionResponse
                self.permissionResponseList = permissionResponse.payload.items
                
                
                self.totalPages = permissionResponse.payload.pagination.totalPages
                self.canLoadMore = self.currentPage < self.totalPages
                
                print("📄 Page \(self.currentPage) of \(self.totalPages)")
            })
            .store(in: &cancellables)
    }
        
      
    func loadMoreIfNeeded(currentItem item: Item) {
        
        guard !isCurrentlyLoadingMore else { return }
        
        
        let thresholdIndex = permissionResponseList.index(permissionResponseList.endIndex, offsetBy: -2)
        
        
        guard thresholdIndex >= 0,
              let itemIndex = permissionResponseList.firstIndex(where: { $0.permissionID == item.permissionID }),
              itemIndex >= thresholdIndex else {
            return
        }
        
        loadMore()
    }
        
    private func loadMore() {
        
        guard !isLoadingMore && !isCurrentlyLoadingMore && canLoadMore else {
            print("⚠️ Cannot load more: isLoadingMore=\(isLoadingMore), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore), canLoadMore=\(canLoadMore)")
            return
        }
        
        currentPage += 1
        isLoadingMore = true
        isCurrentlyLoadingMore = true
        
        print("📥 Loading page \(currentPage)...")
        
        service.getAllOwnPermission(page: currentPage, size: pageSize)
            .delay(for: .milliseconds(500), scheduler: DispatchQueue.main) // Delay to show loading
            .sink(receiveCompletion: { [weak self] completion in
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self?.isLoadingMore = false
                    self?.isCurrentlyLoadingMore = false
                }
                
                if case let .failure(error) = completion {
                    print("❌ Error loading more: \(error)")
                    self?.currentPage -= 1
                }
            }, receiveValue: { [weak self] permissionResponse in
                guard let self = self else { return }
                print("✅ Loaded \(permissionResponse.payload.items.count) more items")
                
                
                self.permissionResponseList.append(contentsOf: permissionResponse.payload.items)
                
                
                self.totalPages = permissionResponse.payload.pagination.totalPages
                self.canLoadMore = self.currentPage < self.totalPages
                
                print("📄 Now at page \(self.currentPage) of \(self.totalPages)")
            })
            .store(in: &cancellables)
    }
        
    func refresh() {
        getRequestPermission()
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
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
            })
            .store(in: &cancellables)
    }
    func updateRequestPermission(permissionId: String, categoryType: String, shiftType: ShiftType, permissionRequest: StaffPermissionRequest) {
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
                print("✅ Successfully fetched \(permissionDetailResponse) items")
                self?.permissionDetailResponse = permissionDetailResponse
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
                
                print("Delete response: \(response.message)")
                print("Status: \(response.status)")
                print("Time: \(response.requestedTime)")
                
                // Store the success message
                self?.deleteSuccessMessage = response.message
                self?.isDeleteSuccess = response.status == "OK"
            })
            .store(in: &cancellables)
    }
    
    
    func postRequestPermission(categoryType: String, shiftType: ShiftType, permissionRequest: StaffPermissionRequest) {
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
            })
            .store(in: &cancellables)
    }

    
}
