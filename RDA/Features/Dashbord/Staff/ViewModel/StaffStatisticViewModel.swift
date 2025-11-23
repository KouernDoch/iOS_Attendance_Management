

import SwiftUI

@MainActor
class StaffStatisticViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var staffStatisticModel: StaffStatisticModel?
    @Published var staffStatisticModelPayload: StaffStatisticModelPayload?
    @Published var staffStatisticModelStaffStats: StaffStatisticModelStaffStats?
    
    private var loadTask: Task<Void, Never>?
    
    func fetchStaffStatistic() async {
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            do{
                isLoading = true
                let response = try await DashboardStaffService.shared.getStaffStatistics()
                staffStatisticModel = response
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                if staffStatisticModel?.status == "OK" {
                    staffStatisticModelPayload = response.payload
                    staffStatisticModelStaffStats = response.payload.staffStats
                    isLoading = false
                }
                isLoading = false
            }catch{
                
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
                errorMessage = error.localizedDescription
                isLoading = false
            }
            isLoading = false
        }
        await loadTask?.value
    }
}
