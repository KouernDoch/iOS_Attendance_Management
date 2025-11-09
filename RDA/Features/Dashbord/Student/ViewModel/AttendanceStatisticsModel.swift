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

import SwiftUI

struct AttendanceStatisticsView: View {
    @StateObject private var viewModel = AttendanceStatisticsViewModel()
    
    var body: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                ProgressView("Loading...")
            } else if let stats = viewModel.data?.payload.studentStats {
                VStack(spacing: 8) {
                    Text("Present: \(stats.present)")
                    Text("Late: \(stats.late)")
                    Text("Absent: \(stats.absent)")
                    Text("Score: \(stats.score)")
                }
                .font(.headline)
                .padding()
            } else if let error = viewModel.errorMessage {
                Text("Error: \(error)").foregroundColor(.red)
            } else {
                Text("No data available.")
            }
        }
        .task {
            await viewModel.statistics()
        }
        .navigationTitle("Student Attendance")
    }
}
