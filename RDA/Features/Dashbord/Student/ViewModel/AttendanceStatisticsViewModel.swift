import Foundation

@MainActor
final class AttendanceStatisticsViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var data: AttendanceStudentStatisticsModel?
    
    private var loadTask: Task<Void, Never>?
    
    func statistics() async {
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            do {
                isLoading = true
                let response = try await DashboardService.shared.statistics()
                data = response
                
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
            } catch {
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
        await loadTask?.value
    }
}
