import Foundation

@MainActor
class StaffOvertimeViewModel: ObservableObject {
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var staffOvertime: StaffOvertimeResponse?
    @Published var listStaffOvertime: StaffOvertimePayload?
    @Published var staffOvertimeList: [StandbyInstructorOvertime] = []
    
    // overtime staff detail response
    @Published var staffOvertimeDetailPayload: StaffOvertimeDetailPayload?
    
    // create overtime staff response
    @Published var createStaffOvertimePayload: CreateStaffOvertimePayload?
    @Published var isCreateSuccess: CreateStaffOvertimeResponse?
    
    // update overtime staff response
    @Published var updateStaffOvertimePayload: UpdateStaffOvertimePayload?
    @Published var isUpdateSuccess: UpdateStaffOvertimeResponse?
    
    // delete overtime staff response
    @Published var deleteStaffOvertimePayload: DeleteStaffOvertimeResponse?
    // reload task
    private var loadTask: Task<Void, Never>?
    
    // pagination
    @Published var pagination: StaffPagination?
    @Published var isLoadingMore = false
    private var currentPage = 1
    
    // filter month
    @Published var selectedMonth: String?
    
    func getStaffOvertime(month: String?) async {
        loadTask?.cancel()
        
        self.selectedMonth = month
        
        // Reset pagination state
        currentPage = 1
        staffOvertimeList = []
        listStaffOvertime = nil
        
        loadTask = Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                let response = try await StaffOvertimeService.shared.getStaffOvertime(
                    page: currentPage,
                    month: selectedMonth
                )
                
                guard !Task.isCancelled else { return }
                
                if response.status == "OK", let payload = response.payload {
                    self.staffOvertime = response
                    self.listStaffOvertime = payload
                    // Only show items from current page (should be 10 or less)
                    self.staffOvertimeList = payload.items
                    self.pagination = payload.pagination
                    print("📊 Total Elements: \(payload.pagination.totalElements)")
                } else {
                    self.errorMessage = response.message
                }
            } catch {
                guard !Task.isCancelled else { return }
                self.errorMessage = error.localizedDescription
                print("❌ Error loading staff overtime: \(error.localizedDescription)")
            }
        }
        await loadTask?.value
    }
    
    // Load next page
    func loadMoreStaffOvertimeIfNeeded(currentItem: StandbyInstructorOvertime) async {
        guard let pagination = pagination else {
            return
        }
        
        // Check if we're near the end of the list
        guard let lastItem = staffOvertimeList.last else {
            return
        }
        
        guard currentItem.standbyInstructorId == lastItem.standbyInstructorId else {
            return
        }
        
        // Check if there are more pages
        guard currentPage < pagination.totalPages else {
            return
        }
        
        // Prevent multiple simultaneous loads
        guard !isLoadingMore else {
            return
        }
        await loadMoreStaffOvertime()
    }
    
    // Load more data
    private func loadMoreStaffOvertime() async {
        isLoadingMore = true
        currentPage += 1
        
        defer { isLoadingMore = false }
        
        do {
            // Add a delay to show loading state (optional, for better UX)
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
            
            let response = try await StaffOvertimeService.shared.getStaffOvertime(page: currentPage,month: selectedMonth)
            
            guard !Task.isCancelled else { return }
            
            if response.status == "OK", let payload = response.payload {
                let newItems = payload.items
                self.staffOvertimeList.append(contentsOf: newItems)
                self.pagination = payload.pagination
                
                // Update payload with combined items
                self.listStaffOvertime = StaffOvertimePayload(
                    items: self.staffOvertimeList,
                    pagination: payload.pagination
                )
                print("✅ Loaded page \(currentPage): +\(newItems.count) items (total: \(staffOvertimeList.count))")
            } else {
                self.errorMessage = response.message
                currentPage -= 1 // Revert page on error
            }
        } catch {
            guard !Task.isCancelled else { return }
            self.errorMessage = error.localizedDescription
            currentPage -= 1 // Revert page on error
            print("❌ Error loading more: \(error.localizedDescription)")
        }
    }
    
    // Refresh data
    func refresh() async {
        await getStaffOvertime(month: selectedMonth)
    }
    
    // Check if we can load more
    var canLoadMore: Bool {
        guard let pagination = pagination else { return false }
        return currentPage < pagination.totalPages
    }
    
    func getStaffOvertimeById(staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do{
            let response = try await StaffOvertimeService.shared.getStaffOvertimeById(staffId: staffId)
            if response.status == "OK"{
                self.staffOvertimeDetailPayload = response.payload
            }else{
                self.errorMessage = response.message
            }
        }catch{
            self.errorMessage = error.localizedDescription
        }
    }
    
    func createStaffOvertime(requestBody: CreateStaffOvertimeRequest) async {
        isLoading = true
        defer {isLoading = false}
        
        self.isCreateSuccess = nil
        
        do{
            let response = try await StaffOvertimeService.shared.createStaffOvertime(requestBody: requestBody)
            self.isCreateSuccess = response
            if response.status == "CREATED"{
                print("Create overtime successfully")
                self.createStaffOvertimePayload = response.payload
                await getStaffOvertime(month: selectedMonth)
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateStaffOvertime(requestBody: UpdateStaffOvertimeRequest, staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        self.isUpdateSuccess = nil
        
        do{
            let response = try await StaffOvertimeService.shared.updateStaffOvertime(requestBody: requestBody, staffId: staffId)
            self.isUpdateSuccess = response
            if response.status == "OK"{
                print("Update overtime successfully")
                self.updateStaffOvertimePayload = response.payload
                await getStaffOvertime(month: selectedMonth)
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
    
    func deleteStaffOvertimeById(staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do{
            let response = try await StaffOvertimeService.shared.deleteStaffOvertimeById(staffId: staffId)
            if response.status == "OK"{
                print("Delete overtime successfully")
                self.deleteStaffOvertimePayload = response
                await getStaffOvertime(month: selectedMonth)
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
}
