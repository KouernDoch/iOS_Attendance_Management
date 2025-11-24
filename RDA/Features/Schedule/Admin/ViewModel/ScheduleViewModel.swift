import SwiftUI

@MainActor
class ScheduleViewModel: ObservableObject{
    
    @Published var userRole: UserRoles = .admin
    @Published var isPopup: Bool = false
    @Published var isShowDownlaod: Bool = false
    @Published var showFileImporter : Bool = false
    @Published var selectedFilterDate: Set<String> = []
    
    @Published var importedData: [String] = []
    @Published var importedSchedules: [ScheduleModel] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var showSuccessAlert = false
    @Published var successMessage = ""
    
    @Published var shedules: [ScheduleModel] = []
    @Published var adminSchedule: ScheduleAdminModel?
    
    private var lastResetDate: Date?
    
    init() {
        checkAndResetIfNeeded()
    }
    
    
    func getSchedule() async {
        do{
            isLoading = true
            let response = try await ScheduleService.shared.getSchedule()
            if response.status == "OK"{
                adminSchedule = response
                isLoading = false
            }
        }catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
        isLoading = false
    }
    
    
    func checkAndResetIfNeeded() {
        let calendar = Calendar.current
        let now = Date()
        
        if let lastReset = lastResetDate {
            if !calendar.isDate(lastReset, inSameDayAs: now) {
                importedSchedules.removeAll()
                lastResetDate = now
            }
        } else {
            lastResetDate = now
        }
    }
    
    func appendImportedSchedules(_ newSchedules: [ScheduleModel]) {
        checkAndResetIfNeeded()
        importedSchedules.append(contentsOf: newSchedules)
    }

    let filterDate = ["Weekday", "Weekend"]
    
    
    
//    @Published var shedules: [ScheduleModel] = [
////        ScheduleModel(
////            instructorName: "Kim jong un",
////            shift: Shift.Morning,
////            startTime: "08:00 am",
////            endTime: "5:00 pm",
////            weekdayType: DayType.Weekday,
////            duration: "8:00",
////            status: ScheduleStatus.Padding
////        ),
////        ScheduleModel(
////            instructorName: "Cher Doch",
////            shift: Shift.Morning,
////            startTime: "01:30 pm",
////            endTime: "5:00 pm",
////            weekdayType: DayType.Weekend,
////            duration: "3:30",
////            status: ScheduleStatus.Completed
////        ),
////        ScheduleModel(
////            instructorName: "Cher Seyha",
////            shift: Shift.Morning,
////            startTime: "08:00 am",
////            endTime: "12:00 pm",
////            weekdayType: DayType.Weekday,
////            duration: "4:00",
////            status: ScheduleStatus.Assinged
////        ),
////        ScheduleModel(
////            instructorName: "Cher Seyha",
////            shift: Shift.Morning,
////            startTime: "08:00 am",
////            endTime: "12:00 pm",
////            weekdayType: DayType.Weekday,
////            duration: "4:00",
////            status: ScheduleStatus.Assinged
////        )
//    ]
    
    func toggle(_ item: String){
        if selectedFilterDate.contains(item){
            selectedFilterDate.remove(item)
        }else{
            selectedFilterDate.insert(item)
        }
    }
    
}


import Foundation

// MARK: - Welcome
struct ScheduleAdminModel: Codable {
    let message, status, requestedTime: String?
    let payload: ScheduleModelPayload?
}

// MARK: - Payload
struct ScheduleModelPayload: Codable {
    let items: [ScheduleModelItem]?
    let pagination: Pagination?
}

// MARK: - Item
struct ScheduleModelItem: Codable {
    let standbyInstructorID, dutyDate: String?
    let instructor: [ScheduleModelInstructor]?
    let startTime, endTime: String?
    let isWeekday: Bool?
    let status: String?
    let isApproved: Bool?
    let totalStudentOvertimes: Int?
    let studentsWithOvertime: [StudentsWithOvertime]?
    let createdAt, updatedAt: String?
    let duration, objective: String?

    enum CodingKeys: String, CodingKey {
        case standbyInstructorID = "standbyInstructorId"
        case dutyDate, instructor, startTime, endTime, isWeekday, status, isApproved, totalStudentOvertimes, studentsWithOvertime, createdAt, updatedAt, duration, objective
    }
}

struct ScheduleModelInstructor: Codable {
    let userID, fullName, email: String?
    let userInfo: UserInfo?
    let className: ClassName?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case fullName, email, userInfo, className
    }
}


enum ClassName: String, Codable {
    case kps = "KPS"
    case pvh = "PVH"
}


enum ScheduleRole: String, Codable {
    case staff = "staff"
    case student = "student"
}
