import SwiftUI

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
    
    private var lastResetDate: Date?
    
    init() {
        checkAndResetIfNeeded()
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
    
    
    
    @Published var shedules: [ScheduleModel] = [
//        ScheduleModel(
//            instructorName: "Kim jong un",
//            shift: Shift.Morning,
//            startTime: "08:00 am",
//            endTime: "5:00 pm",
//            weekdayType: DayType.Weekday,
//            duration: "8:00",
//            status: ScheduleStatus.Padding
//        ),
//        ScheduleModel(
//            instructorName: "Cher Doch",
//            shift: Shift.Morning,
//            startTime: "01:30 pm",
//            endTime: "5:00 pm",
//            weekdayType: DayType.Weekend,
//            duration: "3:30",
//            status: ScheduleStatus.Completed
//        ),
//        ScheduleModel(
//            instructorName: "Cher Seyha",
//            shift: Shift.Morning,
//            startTime: "08:00 am",
//            endTime: "12:00 pm",
//            weekdayType: DayType.Weekday,
//            duration: "4:00",
//            status: ScheduleStatus.Assinged
//        ),
//        ScheduleModel(
//            instructorName: "Cher Seyha",
//            shift: Shift.Morning,
//            startTime: "08:00 am",
//            endTime: "12:00 pm",
//            weekdayType: DayType.Weekday,
//            duration: "4:00",
//            status: ScheduleStatus.Assinged
//        )
    ]
    
    func toggle(_ item: String){
        if selectedFilterDate.contains(item){
            selectedFilterDate.remove(item)
        }else{
            selectedFilterDate.insert(item)
        }
    }
    
}
