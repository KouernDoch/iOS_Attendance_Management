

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
    
    @Published var isPostSuccess: Bool = false
        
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
        
    
    @Published var category: String = ""
    @Published var selectedDate: Date = Date()
    @Published var selectedCheckInTime: Date = Date()
    @Published var shiftType: ShiftType = .defaultValue
    @Published var briefReason: String = ""
    
    func getRequestPermission(month: String?) {
        currentPage = 1
        permissionResponseList = []
        canLoadMore = true
        isCurrentlyLoadingMore = false
        
        isLoading = true
        errorMessage = nil
        
        service.getAllOwnPermission(page: currentPage, size: pageSize, month: month)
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
        
      
    func loadMoreIfNeeded(currentItem item: Item, month: String?) {
        
        guard !isCurrentlyLoadingMore else { return }
        
        
        let thresholdIndex = permissionResponseList.index(permissionResponseList.endIndex, offsetBy: -2)
        
        
        guard thresholdIndex >= 0,
              let itemIndex = permissionResponseList.firstIndex(where: { $0.permissionID == item.permissionID }),
              itemIndex >= thresholdIndex else {
            return
        }
        
        loadMore(month: month)
    }
        
    private func loadMore(month: String?) {
        
        guard !isLoadingMore && !isCurrentlyLoadingMore && canLoadMore else {
            print("⚠️ Cannot load more: isLoadingMore=\(isLoadingMore), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore), canLoadMore=\(canLoadMore)")
            return
        }
        
        currentPage += 1
        isLoadingMore = true
        isCurrentlyLoadingMore = true
        
        print("📥 Loading page \(currentPage)...")
        
        service.getAllOwnPermission(page: currentPage, size: pageSize, month: month)
            .delay(for: .milliseconds(1000), scheduler: DispatchQueue.main)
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
        getRequestPermission(month: "")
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
                print("✅ Successfully update permission")
                self?.permissionDetailResponse = permissionDetailResponse
                self?.permissionDetail = permissionDetailResponse.payload
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(permissionDetailResponse.message)")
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
                
                print("Delete response: \(response.message)")
                print("Status: \(response.status)")
                print("Time: \(response.requestedTime)")
                
                
                self?.deleteSuccessMessage = response.message
                //NativeAlertManager.shared.showSuccess(title: "Success", message: "\(response.message)")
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
                print("✅ Successfully post permission request")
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
