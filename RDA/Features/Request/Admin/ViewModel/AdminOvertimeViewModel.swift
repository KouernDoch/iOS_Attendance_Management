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
    

    
    func getAllOTRequest() {
        isLoading = true
        service.getAllOvertimeRequest()
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    print("❌ Error fetching Overtime admin: \(error)")
                    self?.errorMessage = error.localizedDescription
                }
            }, receiveValue: { [weak self] overtimeResponse in
                guard let self = self else { return }
                
                
                self.overtimeResponse = overtimeResponse
               
                self.overtimeResponseList = overtimeResponse.payload.items
                
                isLoading = false
            })
            .store(in: &cancellables)
    }
    
    func getAllStaffOTRequest(
        month: Int? = 11,
        year: Int? = 2025,
        startDate: String? = nil,
        endDate: String? = nil,
        status: String? = nil,
        isWeekday: Bool? = nil
    ) {
        self.isLoading = true
        
        service.getAllStaffOvertimeRequest(
            month: month,
            year: year,
            startDate: startDate,
            endDate: endDate,
            status: status,
            isWeekday: isWeekday,
            page: 1,
            size: 10
        )
        .sink(receiveCompletion: { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false
            if case let .failure(error) = completion {
                print("❌ Error fetching overtime Staff: \(error)")
                self.errorMessage = error.localizedDescription
            }
        }, receiveValue: { [weak self] overtimeResponse in
            guard let self = self else { return }
            
            //self.overtimeResponse = overtimeResponse
            
            self.overtimeStaffResponseList = overtimeResponse.payload.items
           
            self.isLoading = false
        })
        .store(in: &cancellables)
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
                if(overtimeResponse.status == "OK"){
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
                print("Successfully update status \(overtimeResponse.message)")
                if(overtimeResponse.status == "OK"){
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
