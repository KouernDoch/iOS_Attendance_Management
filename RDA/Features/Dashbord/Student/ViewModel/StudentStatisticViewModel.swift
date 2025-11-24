

import SwiftUI
@MainActor
final class StudentStatisticViewModel: ObservableObject {
    @Published var isLoding: Bool = false
    @Published var errorMessage: String?
    
    @Published var studentStatistic: StudentStatisticModel?
    @Published var studentStatisticModelPayload: StudentStatisticModelPayload?
    @Published var statisticModelStudentStats: StatisticModelStudentStats?
    
    private var loadTask: Task<Void, Never>?
    
    func fetchStudentStatistic() async {
        loadTask?.cancel()
        
        loadTask = Task{
            isLoding = true
            do{
                isLoding = true
                let response = try await DashboardService.shared.getStudentStatistic()
                studentStatistic = response
                
                guard !Task.isCancelled else{
                    isLoding = false
                    return
                }
                
                if response.status == "OK"{
                    studentStatisticModelPayload = response.payload
                    statisticModelStudentStats = response.payload.studentStats
                    isLoding = false
                }
            }catch{
                guard !Task.isCancelled else{
                    isLoding = false
                    return
                }
                
                errorMessage = error.localizedDescription
                isLoding = false
            }
            isLoding = false
        }
        await loadTask?.value
    }
}
