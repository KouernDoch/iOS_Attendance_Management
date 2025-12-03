import SwiftUI
import Foundation

@MainActor
class StandByInstructorViewModel: ObservableObject {
    @Published var instructorID: String?
    
    @Published var standByInstructor: StandbyInstructorResponse?
    
    @Published var standbyInstructorResponsePayload: StandbyInstructorResponsePayload?
    @Published var standbyInstructorItem: [StandbyInstructorItem] = []
    @Published var standbyInstructorItemWithStdent: [StandbyInstructorResponseStudentOvertime] = []
    @Published var standbyInstructorResponseStudentOvertime: [InstructorResponse] = []
    @Published var instructorResponse: [StandbyInstructorResponseStudentOvertime] = []
    
    @Published var standByInstructorByIdResponse: StandByInstructorByIdResponse?
    @Published var standByInstructorByIdModelPayload: StandByInstructorByIdModelPayload?
    
    @Published var isUpdate: Bool = false
    
//    @Published var standByInstructorByIdResponse: StandByInstructorByIdModelPayload?
//    @Published var StandByInstructorByIdResponse: StandByInstructorByIdResponse?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
//    @Published var userRoles: UserRoles = .student
    
    let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter
    }()
    
    var month = Calendar.current.component(.month, from: Date())
    var year = Calendar.current.component(.year, from: Date())
    var startDate: String { 
        return formatter.string(from: Date()) 
    }
    var endDate: String {
        let calendar = Calendar.current
        let today = Date()
        
        guard let range = calendar.range(of: .day, in: .month, for: today),
              let lastDayDate = calendar.date(bySetting: .day, value: range.count, of: today) else {
            return formatter.string(from: Date())
        }
        
        return formatter.string(from: lastDayDate)
    }
    let page = 1
    var size = 10
    
    private var loadTask: Task<Void, Never>?
    
    func fetchStandByInstructor() async {
        loadTask?.cancel()

        loadTask = Task {
            isLoading = true
            do{
                isLoading = true
                let response = try await DashboardService.shared.getStandByInstructor(month: month, year: year, startDate: startDate, endDate: endDate, page: page, size: size)
                standByInstructor = response
                
                print("Endddddd Date: \(endDate)")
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
    
//    func fetchUpdateCompleteOvertime(standByInstructorId: String) async{
//        do{
//            isLoading = true
//            let body = updateCompleteOvertime(isCompleted: true)
//
//            let response = try await DashboardStaffService.shared.updateCompleteOvertime(
//                requestBody: body,
//                standByInstructorId: standByInstructorId
//            )
//            standByInstructor = response
//            isUpdate = true
//            print("Res \(response.status)")
//            if response.status == "OK"{
//                isUpdate = true
//                print("Helloo OKKKKK")
////                await fetchStandByInstructor()
//                standbyInstructorResponsePayload = response.payload
//                standbyInstructorItem = response.payload.items
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            isUpdate = false
//        }
//        isLoading = false
//    }
    
    func fetchUpdateCompleteOvertime(standByInstructorId: String) async{
        do{
            isLoading = true
            let body = updateCompleteOvertime(isCompleted: true)

            let response = try await DashboardStaffService.shared.updateCompleteOvertime(
                requestBody: body,
                standByInstructorId: standByInstructorId
            )
            standByInstructorByIdResponse = response
            standByInstructorByIdModelPayload = response.payload

            isUpdate = true
            print("Res \(response.status)")
            if response.status == "OK"{
                isUpdate = true
                print("Helloo OKKKKK")
                await fetchStandByInstructor()
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Error", message: error.localizedDescription)
            isUpdate = false
        }
        isLoading = false
    }
}
