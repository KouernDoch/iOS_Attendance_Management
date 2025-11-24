import Foundation

@MainActor
class OvertimeRequestViewModel: ObservableObject{
    
    static let shared = OvertimeRequestViewModel()
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var overtime: OvertimeResponse?
    @Published var overtimeResponsePayload: OvertimeResponsePayload?
    @Published var overtimeResponseList: [OvertimeResponseItem] = []
    
    
    // overtime detail response
    @Published var overtimeDetailPayload: OvertimeDetailPayload?
    
    // create overtime response
    @Published var createOvertimePayload: CreateOvertimePayload?
    @Published var isCreateSuccess: CreateOvertimeResponse?
    
    // update overtime response
    @Published var updateOvertimePayload: UpdateOvertimePayload?
    @Published var isUpdateSuccess: UpdateOvertimeResponse?
    
    // delete overtime response
    @Published var deleteOvertimePayload: DeleteOvertimeResponse?
    
    // reload task
    private var loadTask: Task<Void, Never>?
    
    // pagination
    @Published var pagination: OvertimeResponsePagination?
    @Published var isLoadingMore = false
    private var currentPage = 1
    
    // filter month
    @Published var selectedMonth: String?
    
    func getMyOvertime(month: String?) async {
        loadTask?.cancel()
        
        self.selectedMonth = month
        // Reset pagination state
        currentPage = 1
        overtimeResponseList = []
        overtimeResponsePayload = nil
        
        loadTask = Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                // API call with page=1, size=10
                let response = try await OvertimeService.shared.getMyOvertime(page: currentPage,month: selectedMonth)
                
                guard !Task.isCancelled else { return }
                
                if response.status == "OK" {
                    self.overtime = response
                    self.overtimeResponsePayload = response.payload
                    // Only show items from current page (should be 10 or less)
                    self.overtimeResponseList = response.payload.items
                    self.pagination = response.payload.pagination
                    
                    print("📊 Pagination - Current: \(response.payload.pagination.currentPage), Total Pages: \(response.payload.pagination.totalPages), Page Size: \(response.payload.pagination.pageSize)")
                    print("📊 Total Elements: \(response.payload.pagination.totalElements)")
                } else {
                    self.errorMessage = response.message
                }
            } catch {
                guard !Task.isCancelled else { return }
                self.errorMessage = error.localizedDescription
                print("❌ Error loading overtime: \(error.localizedDescription)")
            }
        }
        await loadTask?.value
    }
    
    // Load next page
    func loadMoreOvertimeIfNeeded(currentItem: OvertimeResponseItem) async {
        guard let pagination = pagination else {
            return
        }
        
        // Check if we're near the end of the list
        guard let lastItem = overtimeResponseList.last else {
            return
        }
        
        guard currentItem.overtimeID == lastItem.overtimeID else {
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
        await loadMoreOvertime()
    }
    
    // Load more data
    private func loadMoreOvertime() async {
        isLoadingMore = true
        currentPage += 1
        
        defer { isLoadingMore = false }
        
        do {
            let response = try await OvertimeService.shared.getMyOvertime(page: currentPage,month: selectedMonth)
            
            try await Task.sleep(nanoseconds: 1_000_000_000)
            
            guard !Task.isCancelled else { return }
            
            if response.status == "OK" {
                let newItems = response.payload.items
                self.overtimeResponseList.append(contentsOf: newItems)
                self.pagination = response.payload.pagination
                
                // Update payload with combined items
                self.overtimeResponsePayload = OvertimeResponsePayload(
                    items: self.overtimeResponseList,
                    pagination: response.payload.pagination
                )
                
                print("✅ Loaded page \(currentPage): +\(newItems.count) items (total: \(overtimeResponseList.count))")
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
        await getMyOvertime(month: selectedMonth)
    }
    
    // Check if we can load more
    var canLoadMore: Bool {
        guard let pagination = pagination else { return false }
        return currentPage < pagination.totalPages
    }
    
    func getOvertimeById(overtimeId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do {
            let response = try await OvertimeService.shared.getOvertimeById(overtimeId: overtimeId)
            if response.status == "OK" {
                self.overtimeDetailPayload = response.payload
            }else {
                self.errorMessage = response.message
            }
        }catch{
            self.errorMessage = error.localizedDescription
        }
    }
    
    func createOvertime(requestBody: CreateOvertimeRequestResponse) async {
        isLoading = true
        defer { isLoading = false }
        
        self.isCreateSuccess = nil
        
        do {
            let response = try await OvertimeService.shared.createOvertime(requestBody: requestBody)
            self.isCreateSuccess = response
            if response.status == "CREATED" {
                print("Create overtime success")
                self.createOvertimePayload = response.payload
                await getMyOvertime(month: selectedMonth)
            } else {
                print("Backend returned error:", response.message)
                self.errorMessage = response.message
            }
        } catch {
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateOvertime(requestBody: UpdateOvertimeRequest, overtimeId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        self.isUpdateSuccess = nil
        
        do {
            let response = try await OvertimeService.shared.updateOvertime(requestBody: requestBody, overtimeId: overtimeId)
            self.isUpdateSuccess = response
            if response.status == "OK" {
                print("Update overtime success")
                self.updateOvertimePayload = response.payload
                await getMyOvertime(month: selectedMonth)
            }else {
                print("Backend returned error:", response.message)
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
    
    func deleteOvertime(overtimeId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do{
            let response = try await OvertimeService.shared.deleteOvertime(overtimeId: overtimeId)
            if response.status == "OK" {
                print("Delete overtime success")
                self.deleteOvertimePayload = response
                await getMyOvertime(month: selectedMonth)
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
}
