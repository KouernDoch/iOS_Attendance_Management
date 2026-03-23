import SwiftUI
import Combine
class AdminOvertimeViewModel: ObservableObject {
    
    @Published var overtimeResponse: AdminOvertimeResponse?
    @Published var overtimeResponseList: [AdminOTItemPayload] = []
    @Published var overtimeStaffResponseList: [AdminOTItemPayload] = []
    
    @Published var overtimeDetailResponse: AdminOTItemPayload?
    
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var isUpdateStatusSuccess: Bool = false
    
    private let service = AdminOvertimeService()
    private var cancellables =  Set<AnyCancellable>()
    
    @Published var isLoadingMore: Bool = false
    private var currentPage: Int = 1
    private var pageSize: Int = 10
    private var totalPages: Int = 1
    private var canLoadMore: Bool = true
    private var isCurrentlyLoadingMore: Bool = false
    
    @Published var isLoadingMoreST: Bool = false
    private var currentPageST: Int = 1
    private var pageSizeST: Int = 10
    private var totalPagesST: Int = 1
    private var canLoadMoreST: Bool = true
    private var isCurrentlyLoadingMoreST: Bool = false

    
    func getAllOTRequest() {
        currentPage = 1
        canLoadMore = true
        isCurrentlyLoadingMore = false
        isLoadingMore = false
        overtimeResponseList = []
        
        isLoading = true
        errorMessage = nil
        
        service.getAllOvertimeRequest(page: currentPage, size: pageSize)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching Overtime admin: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] overtimeResponse in
                guard let self = self else { return }
                print("✅ Successfully fetched overtime request items")
                
                self.overtimeResponse = overtimeResponse
                self.overtimeResponseList = overtimeResponse.payload.items
                
                // Update pagination info
                self.totalPages = overtimeResponse.payload.pagination.totalPages
                self.canLoadMore = self.currentPage < self.totalPages
                
                print("📄 Page \(self.currentPage)/\(self.totalPages)")
            })
            .store(in: &cancellables)
    }

    
    func loadMoreOTRequests() {
        guard canLoadMore, !isCurrentlyLoadingMore, !isLoading else {
            print("⚠️ Cannot load more: canLoadMore=\(canLoadMore), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore)")
            return
        }
        
        isCurrentlyLoadingMore = true
        isLoadingMore = true
        currentPage += 1
        
        print("📥 Loading page \(currentPage)...")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self = self else { return }
            
            self.service.getAllOvertimeRequest(page: self.currentPage, size: self.pageSize)
                .sink(receiveCompletion: { [weak self] completion in
                    guard let self = self else { return }
                    self.isLoadingMore = false
                    self.isCurrentlyLoadingMore = false
                    
                    if case let .failure(error) = completion {
                        print("❌ Error loading more: \(error)")
                        self.errorMessage = error.localizedDescription
                        self.currentPage -= 1
                    }
                }, receiveValue: { [weak self] overtimeResponse in
                    guard let self = self else { return }
                    print("✅ Successfully loaded more items")
                    
                    self.overtimeResponseList.append(contentsOf: overtimeResponse.payload.items)
                    
                    self.totalPages = overtimeResponse.payload.pagination.totalPages
                    self.canLoadMore = self.currentPage < self.totalPages
                    
                    print("📄 Page \(self.currentPage)/\(self.totalPages), Total items: \(self.overtimeResponseList.count)")
                })
                .store(in: &self.cancellables)
        }
    }

    func shouldLoadMoreOT(currentItem item: AdminOTItemPayload) -> Bool {
        guard let lastItem = overtimeResponseList.last else { return false }
        // Assuming AdminOTItemPayload has an id property - adjust based on your model
        return item.standbyInstructorID == lastItem.standbyInstructorID && canLoadMore
    }

    func refreshOTRequests() {
        getAllOTRequest()
    }
    
    
    

    
    
    func getAllStaffOTRequest(date: String?) {
        currentPageST = 1
        canLoadMoreST = true
        isCurrentlyLoadingMoreST = false
        isLoadingMoreST = false
        overtimeStaffResponseList = []
        
        isLoading = true
        errorMessage = nil
        
        service.getAllStaffOvertimeRequest(
            date: date,
            page: currentPageST,
            size: pageSizeST
        )
        .sink(receiveCompletion: { [weak self] completion in
            self?.isLoading = false
            if case let .failure(error) = completion {
                print("❌ Error fetching overtime Staff: \(error)")
                self?.errorMessage = error.localizedDescription
            }
        }, receiveValue: { [weak self] overtimeResponse in
            guard let self = self else { return }
            print("✅ Successfully fetched staff overtime items")
            
            //self.overtimeResponse = overtimeResponse
            self.overtimeStaffResponseList = overtimeResponse.payload.items
            
            // Update pagination info
            self.totalPages = overtimeResponse.payload.pagination.totalPages
            self.canLoadMore = self.currentPage < self.totalPages
            
            print("📄 Page \(self.currentPage)/\(self.totalPages)")
        })
        .store(in: &cancellables)
    }

    
    func loadMoreStaffOTRequests(date: String?) {
        guard canLoadMoreST, !isCurrentlyLoadingMoreST, !isLoading else {
            print("⚠️ Cannot load more: canLoadMore=\(canLoadMoreST), isCurrentlyLoadingMore=\(isCurrentlyLoadingMore)")
            return
        }
        
        isCurrentlyLoadingMoreST = true
        isLoadingMoreST = true
        currentPageST += 1
        
        print("📥 Loading page \(currentPageST)...")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self = self else { return }
            
            self.service.getAllStaffOvertimeRequest(
                date: date,
                page: self.currentPageST,
                size: self.pageSizeST
            )
            .sink(receiveCompletion: { [weak self] completion in
                guard let self = self else { return }
                self.isLoadingMoreST = false
                self.isCurrentlyLoadingMoreST = false
                
                if case let .failure(error) = completion {
                    print("❌ Error loading more staff OT: \(error)")
                    self.errorMessage = error.localizedDescription
                    self.currentPageST -= 1
                }
            }, receiveValue: { [weak self] overtimeResponse in
                guard let self = self else { return }
                print("✅ Successfully loaded more staff OT items")
                
                self.overtimeStaffResponseList.append(contentsOf: overtimeResponse.payload.items)
                
                self.totalPagesST = overtimeResponse.payload.pagination.totalPages
                self.canLoadMoreST = self.currentPageST < self.totalPagesST
                
                print("📄 Page \(self.currentPage)/\(self.totalPages), Total items: \(self.overtimeStaffResponseList.count)")
            })
            .store(in: &self.cancellables)
        }
    }

    
    func shouldLoadMoreStaffOT(currentItem item: AdminOTItemPayload) -> Bool {
        guard let lastItem = overtimeStaffResponseList.last else { return false }
        // Adjust the property name based on your actual model
        return item.standbyInstructorID == lastItem.standbyInstructorID && canLoadMoreST
    }

    
    func refreshStaffOTRequests(date: String?) {
        getAllStaffOTRequest(date: date)
    }

        
    func getOvertimeByID(overtimeID: String){
        isLoading = true
        
        service.getOvertimeByID(overtimeID: overtimeID)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching permissions: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] overtimeResponse in
                
                self?.overtimeDetailResponse = overtimeResponse.payload
                print("Successfully fetched Oveartime Request \(overtimeResponse.message) items")
                self?.isLoading = false
            })
            .store(in: &cancellables)
    }
    
    func updateOvertimeStatus(overtimeID: String, status: Status,responseDialog: AdminPermissionRequest){
        isLoading = true
        
        service.updateOvertimeStatus(overtimeID: overtimeID, status: status, responseDialog: responseDialog)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching Overtime: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] overtimeResponse in
                
                
                self?.overtimeDetailResponse = overtimeResponse.payload
                print("Successfully update status \(overtimeResponse.message)")
                NativeAlertManager.shared.showSuccess(title: "Success", message: "\(overtimeResponse.message)")
                if(overtimeResponse.status == "200"){
                    self?.isUpdateStatusSuccess = true
                }
                self?.isLoading = false
            })
            .store(in: &cancellables)
    }
    
    func updateStaffOvertimeStatus(overtimeID: String, status: Status,responseDialog: AdminPermissionRequest){
        isLoading = true
        
        service.updateOvertimeStatus(overtimeID: overtimeID, status: status, responseDialog: responseDialog)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching Overtime: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] overtimeResponse in
                
                
                self?.overtimeDetailResponse = overtimeResponse.payload
                
                if(overtimeResponse.status == "OK"){
                    print("Successfully update status \(overtimeResponse.message)")
                    self?.isUpdateStatusSuccess = true
                }
                self?.isLoading = false
            })
            .store(in: &cancellables)
    }
    
    private func formattedDate(daysAgo: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM, yyyy"
        return formatter.string(from: date)
    }
    
    func resetUpdateSuccess() {
        isUpdateStatusSuccess = false
    }
}
