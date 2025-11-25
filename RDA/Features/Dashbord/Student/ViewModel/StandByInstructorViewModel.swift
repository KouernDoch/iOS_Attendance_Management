import SwiftUI

@MainActor
class StandByInstructorViewModel: ObservableObject {
    @Published var instructorID: String?
    
    @Published var standByInstructor: StandbyInstructorResponse?
    
    @Published var standbyInstructorResponsePayload: StandbyInstructorResponsePayload?
    @Published var standbyInstructorItem: [StandbyInstructorItem] = []
    @Published var standbyInstructorItemWithStdent: [StandbyInstructorResponseStudentOvertime] = []
    @Published var standbyInstructorResponseStudentOvertime: [InstructorResponse] = []
    @Published var instructorResponse: [StandbyInstructorResponseStudentOvertime] = []
    
    @Published var standByInstructorByIdResponse: StandByInstructorByIdModelPayload?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
//    @Published var userRoles: UserRoles = .student
    
    let month = Calendar.current.component(.month, from: Date())
    let year = Calendar.current.component(.year, from: Date())
    let page = 1
    var size = 40
    
    private var loadTask: Task<Void, Never>?
    
    func fetchStandByInstructor() async {
        loadTask?.cancel()

        loadTask = Task {
            isLoading = true
            do{
                isLoading = true
                let response = try await DashboardService.shared.getStandByInstructor(month: month, year: year, page: page, size: size)
                standByInstructor = response
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }

                if response.status == "OK" {
                    standbyInstructorResponsePayload = response.payload
                    
                    standbyInstructorItem = response.payload.items                    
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
        }
        await loadTask?.value
    }
    
    func fetchInstuctorByID(instructorID: String) async {
        do{
            isLoading = true
            let response = try await DashboardService.shared.getStandByInstructorByID(instructorID: instructorID)
            if response.status == "OK"{
                instructorResponse = response.payload.studentsWithOvertime
//                standByInstructorByIdResponse = response.payload
                isLoading = false
            }
        }catch{
            errorMessage = error.localizedDescription
            isLoading = false
        }
        isLoading = false
    }
}
