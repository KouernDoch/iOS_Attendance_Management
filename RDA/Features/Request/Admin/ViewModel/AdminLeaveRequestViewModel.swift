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
    
    @Published var selectedRole: SelectFilterRoleUser?
    @Published var selectedStartDate: Date?
    @Published var selectedEndDate: Date?
    @Published var selectedClassId: String?
    @Published var selectedShiftType: ShiftType?
    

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
               
                self?.adminLeaveRequestResponse = permissionResponse
                self?.adminLeaveRequestListResponse = permissionResponse.payload
            })
            .store(in: &cancellables)
    }
    
    
//    @Published var isLoadingMore: Bool = false
//    private var currentPage: Int = 1
//    private var pageSize: Int = 10
//    private var totalPages: Int = 1
//    private var canLoadMore: Bool = true
//    private var isCurrentlyLoadingMore: Bool = false
//    
//
//    func getAllRequestLeave(roleType: String?, startDate: String?, endDate: String? = nil, classId: String? = nil, shiftType: String? = nil) {
//        // Reset pagination state
//        currentPage = 1
//        canLoadMore = true
//        isCurrentlyLoadingMore = false
//        isLoadingMore = false
//        adminLeaveRequestListResponse = []
//        
//        isLoading = true
//        errorMessage = nil
//        
//        service.getAllPermissionRequest(
//            page: currentPage,
//            size: pageSize,
//            roleType: roleType,
//            startDate: startDate,
//            endDate: endDate,
//            classId: classId,
//            shiftType: shiftType
//        )
//        .sink(receiveCompletion: { [weak self] completion in
//            self?.isLoading = false
//            if case let .failure(error) = completion {
//                print("❌ Error fetching permissions: \(error)")
//                self?.errorMessage = error.localizedDescription
//            }
//        }, receiveValue: { [weak self] permissionResponse in
//            guard let self = self else { return }
//            print("✅ Successfully fetched permission request items")
//            
//            self.adminLeaveRequestResponse = permissionResponse
//            self.adminLeaveRequestListResponse = permissionResponse.payload.items
//            
//            // Update pagination info
//            self.totalPages = permissionResponse.payload.pagination.totalPages
//            self.canLoadMore = self.currentPage < self.totalPages
//            
//            print("📄 Page \(self.currentPage)/\(self.totalPages)")
//        })
//        .store(in: &cancellables)
//    }
//
//    func loadMoreRequestLeave(roleType: String? = "", startDate: String? =  "", endDate: String? = nil, classId: String? = nil, shiftType: String? = nil) {
//        guard canLoadMore, !isCurrentlyLoadingMore, !isLoading else {
//            print("⚠️ Cannot load more: canLoadMore=\(canLoadMore), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore)")
//            return
//        }
//        
//        isCurrentlyLoadingMore = true
//        isLoadingMore = true
//        currentPage += 1
//        
//        print("📥 Loading page \(currentPage)...")
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
//            guard let self = self else { return }
//            
//            self.service.getAllPermissionRequest(
//                page: self.currentPage,
//                size: self.pageSize,
//                roleType: roleType,
//                startDate: startDate,
//                endDate: endDate,
//                classId: classId,
//                shiftType: shiftType
//            )
//            .sink(receiveCompletion: { [weak self] completion in
//                guard let self = self else { return }
//                self.isLoadingMore = false
//                self.isCurrentlyLoadingMore = false
//                
//                if case let .failure(error) = completion {
//                    print("❌ Error loading more: \(error)")
//                    self.errorMessage = error.localizedDescription
//                    self.currentPage -= 1
//                }
//            }, receiveValue: { [weak self] permissionResponse in
//                guard let self = self else { return }
//                print("✅ Successfully loaded more items")
//                
//                self.adminLeaveRequestListResponse.append(contentsOf: permissionResponse.payload.items)
//                
//                self.totalPages = permissionResponse.payload.pagination.totalPages
//                self.canLoadMore = self.currentPage < self.totalPages
//                
//                print("📄 Page \(self.currentPage)/\(self.totalPages), Total items: \(self.adminLeaveRequestListResponse.count)")
//            })
//            .store(in: &self.cancellables)
//        }
//    }
//
//    func shouldLoadMoreRequestLeave(currentItem item: AdminLeaveRequestPayload) -> Bool {
//        guard let lastItem = adminLeaveRequestListResponse.last else { return false }
//        return item.leaveID == lastItem.leaveID && canLoadMore  // Replace 'id' with your unique identifier property
//    }
//
//    func refreshRequestLeave(roleType: String?, startDate: String?, endDate: String? = nil, classId: String? = nil, shiftType: String? = nil) {
//        getAllRequestLeave(roleType: roleType, startDate: startDate, endDate: endDate, classId: classId, shiftType: shiftType)
//    }
//    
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
            }, receiveValue: { permissionResponse in
                print("✅ Successfully  \(permissionResponse.message)")
                NativeAlertManager.shared.showSuccess(title: "Success", message: "\(permissionResponse.message)")
                if(permissionResponse.status == "OK"){
                    self.isUpdateSuccess = true
                }
                self.adminLeaveDetailResponse = permissionResponse.payload
            })
            .store(in: &cancellables)
    }
    
    func resetUpdateSuccess() {
        isUpdateSuccess = false
    }
    
}
