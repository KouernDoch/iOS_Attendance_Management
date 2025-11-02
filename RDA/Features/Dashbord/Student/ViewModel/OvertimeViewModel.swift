

import Foundation

class OvertimeViewModel: ObservableObject {
    @Published var overtimeList: [Overtime] = []
    
    init() {
        data()
    }
    
    func data() {
        overtimeList = [
            Overtime(studentName: "Sou Phallin", studetClass: "PVH", startTime: "09:00 am", endTime: "03:00 pm", duration: "4.5"),
            Overtime(studentName: "San Simaneth", studetClass: "PVH", startTime: "09:00 am", endTime: "04:00 pm", duration: "5.5"),
            Overtime(studentName: "Morng Many", studetClass: "PVH", startTime: "09:00 am", endTime: "03:00 pm", duration: "4.5"),
            Overtime(studentName: "Mouern Sovanara", studetClass: "PVH", startTime: "10:00 am", endTime: "05:00 pm", duration: "5.5")
        ]
    }
    
    func joinOvertime() {
        print("Join Overtime Clicked ✅")
    }
}

