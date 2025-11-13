import Foundation

@MainActor
final class AttendanceStatisticsViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var data: AttendanceStudentStatisticsModel?
    
    func statistics() async {
        do {
            isLoading = true
            let response = try await DashboardService.shared.statistics()
            data = response
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
