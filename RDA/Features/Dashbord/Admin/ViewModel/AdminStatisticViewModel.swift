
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
    
    @Published var selectedClass : String = "All"
    
    let classes = ["ALL", "PVH", "KPS", "BTB", "PP", "SR"]
    
    //compute stats based on filtter
    var filteredStats: AdminStatisticModelAdminStats? {
        guard let stats = adminStatistic?.payload.adminStats else {
            return AdminStatisticModelAdminStats(
                studentPresent: 0,
                studentLate: 0,
                studentAbsent: 0,
                staffPresent: 0,
                staffLate: 0,
                staffAbsent: 0,
                totalStudent: 0,
                totalStaff: 0)
        }
        
        // if it is no filter
        if selectedClass == "ALL" {
            return stats
        }
        
        switch selectedClass {
        case "PVH" :
            return AdminStatisticModelAdminStats(
                studentPresent: stats.studentPresent,
                studentLate: stats.studentLate,
                studentAbsent: stats.studentAbsent,
                staffPresent: stats.staffPresent,
                staffLate: stats.staffLate,
                staffAbsent: stats.staffAbsent,
                totalStudent: stats.totalStudent,
                totalStaff: stats.totalStaff)
        case "KPS" :
            return AdminStatisticModelAdminStats(
                studentPresent: stats.studentPresent,
                studentLate: stats.studentLate,
                studentAbsent: stats.studentAbsent,
                staffPresent: stats.staffPresent,
                staffLate: stats.staffLate,
                staffAbsent: stats.staffAbsent,
                totalStudent: stats.totalStudent,
                totalStaff: stats.totalStaff)
        case "BTB" :
            return AdminStatisticModelAdminStats(
                studentPresent: stats.studentPresent,
                studentLate: stats.studentLate,
                studentAbsent: stats.studentAbsent,
                staffPresent: stats.staffPresent,
                staffLate: stats.staffLate,
                staffAbsent: stats.staffAbsent,
                totalStudent: stats.totalStudent,
                totalStaff: stats.totalStaff)
        case "PP" :
            return AdminStatisticModelAdminStats(
                studentPresent: stats.studentPresent,
                studentLate: stats.studentLate,
                studentAbsent: stats.studentAbsent,
                staffPresent: stats.staffPresent,
                staffLate: stats.staffLate,
                staffAbsent: stats.staffAbsent,
                totalStudent: stats.totalStudent,
                totalStaff: stats.totalStaff)
        case "SR" :
            return AdminStatisticModelAdminStats(
                studentPresent: stats.studentPresent,
                studentLate: stats.studentLate,
                studentAbsent: stats.studentAbsent,
                staffPresent: stats.staffPresent,
                staffLate: stats.staffLate,
                staffAbsent: stats.staffAbsent,
                totalStudent: stats.totalStudent,
                totalStaff: stats.totalStaff)
            
        default :
            return stats
        }
    }
    
    func fetchAdminStatistic() async {
        loadTask?.cancel()

        loadTask = Task {
            isLoading = true
            errorMessage = nil
            adminStatisticModelPayload = nil
            do{
                isLoading = true
                
//                var url = APIEndpoints.statistic
//                
//                if let classId {
//                    url += "?classId=\(classId)"
//                }
                let response = try await DashboardAdminService.shared.getAdminStatistic()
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
