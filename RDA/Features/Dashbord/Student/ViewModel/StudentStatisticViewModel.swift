

import SwiftUI
@MainActor
final class StudentStatisticViewModel: ObservableObject {
    @Published var isLoding: Bool = false
    @Published var errorMessage: String?
    
    @Published var studentStatistic: StudentStatisticModel?
    @Published var studentStatisticModelPayload: StudentStatisticModelPayload?
    @Published var statisticModelStudentStats: StatisticModelStudentStats?
    
    func fetchStudentStatistic() async {
        do{
            isLoding = true
            let response = try await DashboardService.shared.getStudentStatistic()
            studentStatistic = response
            if response.status == "OK"{
                studentStatisticModelPayload = response.payload
                statisticModelStudentStats = response.payload.studentStats
                isLoding = false
            }
        }catch{
            errorMessage = error.localizedDescription
            isLoding = false
        }
        isLoding = false
    }
}
