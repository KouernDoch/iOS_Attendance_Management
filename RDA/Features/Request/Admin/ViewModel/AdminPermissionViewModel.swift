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
    
    @Published var selectedRole: SelectFilterRoleUser? = nil
    @Published var selectedStartDate: Date? = nil
    @Published var selectedStatusType: Status? = nil
    @Published var selectedCategoryType: String = ""
        
    @Published var deleteSuccessMessage: String?
    @Published var isDeleteSuccess = false
    @Published var isUpdateStatusSuccess: Bool = false
    
    private let service = AdminPermissionService()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var isLoadingMore: Bool = false
    private var currentPageST: Int = 1
    private var pageSizeST: Int = 10
    private var totalPagesST: Int = 1
    private var canLoadMoreST: Bool = true
    private var isCurrentlyLoadingMore: Bool = false

    
    func getRequestPermission(
        roleType: String? = nil,
        requestDate: String?,
        statusType: String?,
        categoryType: String?
    ) {
        
        currentPageST = 1
        totalPagesST = 1
        canLoadMoreST = true
        isCurrentlyLoadingMore = false
        isLoadingMore = false
        adminPermissionListResponse = []

        isLoading = true
        errorMessage = nil

        service.getAllPermissionRequest(
            page: currentPageST,
            size: pageSizeST,
            roleType: roleType,
            requestDate: requestDate,
            statusType: statusType,
            categoryType: categoryType
        )
        .sink(receiveCompletion: { [weak self] completion in
            self?.isLoading = false
            if case let .failure(error) = completion {
                self?.errorMessage = error.localizedDescription
            }
        }, receiveValue: { [weak self] response in
            guard let self = self else { return }

            self.adminPermissionResponse = response
            self.adminPermissionListResponse = response.payload.items

            // Update pagination
            self.totalPagesST = response.payload.pagination.totalPages
            self.canLoadMoreST = self.currentPageST < self.totalPagesST

            print("📄 Page \(self.currentPageST)/\(self.totalPagesST)")
        })
        .store(in: &cancellables)
    }
    
    func loadMorePermissionRequest(
        roleType: String? = nil,
        requestDate: String?,
        statusType: String?,
        categoryType: String?
    ) {
        guard canLoadMoreST, !isCurrentlyLoadingMore, !isLoading else {
            print("⚠️ Skipped load more.")
            return
        }

        isCurrentlyLoadingMore = true
        isLoadingMore = true
        currentPageST += 1

        print("📥 Loading page \(currentPageST)...")


        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }

            self.service.getAllPermissionRequest(
                page: self.currentPageST,
                size: self.pageSizeST,
                roleType: roleType,
                requestDate: requestDate,
                statusType: statusType,
                categoryType: categoryType
            )
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                self.isLoadingMore = false
                self.isCurrentlyLoadingMore = false

                if case let .failure(error) = completion {
                    print("❌ Error loading more: \(error.localizedDescription)")
                    self.errorMessage = error.localizedDescription
                    self.currentPageST -= 1
                }
            }, receiveValue: { [weak self] response in
                guard let self = self else { return }

                print("✅ Loaded more items")

                // Append new items
                self.adminPermissionListResponse.append(contentsOf: response.payload.items)

                // Update pagination
                self.totalPagesST = response.payload.pagination.totalPages
                self.canLoadMoreST = self.currentPageST < self.totalPagesST

                print("📄 Page \(self.currentPageST)/\(self.totalPagesST) — Total items: \(self.adminPermissionListResponse.count)")
            })
            .store(in: &self.cancellables)
        }
    }

    func shouldLoadMorePermission(currentItem item: ItemAdmin) -> Bool {
        guard let lastItem = adminPermissionListResponse.last else { return false }
        return item.permissionID == lastItem.permissionID && canLoadMoreST
    }

    func refreshPermissionRequest(
        roleType: String? = nil,
        requestDate: String?,
        statusType: String?,
        categoryType: String?
    ) {
        getRequestPermission(
            roleType: roleType,
            requestDate: requestDate,
            statusType: statusType,
            categoryType: categoryType
        )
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
