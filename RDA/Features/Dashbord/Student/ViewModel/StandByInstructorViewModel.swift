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
    
//    func fetchStandByInstructor() async {
//        do{
//            isLoading = true
//            let response = try await DashboardService.shared.getAttendanceToday()
////            let response = try await DashboardService.shared.getStandByInstructor()
////            standByInstructor = response
//            if response.status == "OK"{
////                standbyInstructorItem = response.payload
////                standbyInstructorItemWithStdent = response.payload.items.flatMap{
////                    $0.studentsWithOvertime
////                }
//                print("Stand by instructor success")
//                isLoading = false
//                print(
//                    "fetch standby instructor: ",
////                    response.payload.items[28].studentsWithOvertime
//                )
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            isLoading = false
//        }
//        isLoading = false
//    }
    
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
//                    let today = Calendar.current.startOfDay(for: Date())
//                    let dateFormatter = DateFormatter()
//                    dateFormatter.dateFormat = "dd-MM-yyyy"  // match your API format
                    
//                    standbyInstructorItem = response.payload.items.filter { item in
//                        if let dutyDate = dateFormatter.date(from: item.dutyDate) {
////                            print("Testtttt : \(response.payload.items.map {$0.dutyDate})")
//                            let dutyDateStart = Calendar.current.startOfDay(for: dutyDate)
//                            
//                            print("Duty Dateeeeee: \(item.dutyDate) -> \(dutyDateStart), Today: \(today), Include: \(dutyDateStart >= today)")
//
//                            return dutyDateStart >= today
//                        }
//                        return false
//                    }
                    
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
//                standbyInstructorResponseStudentOvertime = response.payload as! [InstructorResponse]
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
