
import Foundation

@MainActor
class AdminStatisticViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
//    @Published var hasLoad: Bool = false
    private var loadTask: Task<Void, Never>?
    
    @Published var adminStatistic: AdminStatisticModel?
    @Published var adminStatisticModelPayload: AdminStatisticModelPayload?
    @Published var adminStatisticModelAdminStats: AdminStatisticModelAdminStats?
    
    @Published var selectedClass : String? = nil
    
    func fetchAdminStatistic() async {
        loadTask?.cancel()

        loadTask = Task {
            isLoading = true
            errorMessage = nil
            adminStatisticModelPayload = nil
            do{
                isLoading = true
                
                var url = APIEndpoints.statistic
                
                if let classId = selectedClass {
                    url += "?classId=\(classId)"
                }
                
                let response = try await DashboardAdminService.shared.getAdminStatistic(url: url)
                adminStatistic = response
                
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                if response.status == "OK" {
                    adminStatisticModelPayload = response.payload
                    adminStatisticModelAdminStats = response.payload.adminStats
                    isLoading = false
                }
            }catch{
                
                guard !Task.isCancelled else {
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
