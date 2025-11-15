
import Foundation

@MainActor
class AdminStatisticViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var adminStatistic: AdminStatisticModel?
    @Published var adminStatisticModelPayload: AdminStatisticModelPayload?
    @Published var adminStatisticModelAdminStats: AdminStatisticModelAdminStats?
    
    func fetchAdminStatistic() async {
        do{
            isLoading = true
            let response = try await DashboardAdminService.shared.getAdminStatistic()
            adminStatistic = response
            if response.status == "OK" {
                adminStatisticModelPayload = response.payload
                adminStatisticModelAdminStats = response.payload.adminStats
                isLoading = false
            }
        }catch{
            errorMessage = error.localizedDescription
            isLoading = false
        }
        isLoading = false
    }
}
