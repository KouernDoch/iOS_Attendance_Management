

import SwiftUI

@MainActor
class StaffStatisticViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var staffStatisticModel: StaffStatisticModel?
    @Published var staffStatisticModelPayload: StaffStatisticModelPayload?
    @Published var staffStatisticModelStaffStats: StaffStatisticModelStaffStats?
    
    func fetchStaffStatistic() async {
        do{
            isLoading = true
            let response = try await DashboardStaffService.shared.getStaffStatistics()
            staffStatisticModel = response
            if staffStatisticModel?.status == "OK" {
                staffStatisticModelPayload = response.payload
                staffStatisticModelStaffStats = response.payload.staffStats
                isLoading = false
            }
            isLoading = false
        }catch{
            errorMessage = error.localizedDescription
            isLoading = false
        }
        isLoading = false
    }
}
