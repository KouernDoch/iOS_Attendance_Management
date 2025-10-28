import SwiftUI


struct ScheduleModel: Identifiable, Codable{
    var id = UUID()
    let instructorName: String
    let shift: Shift
    let startTime: String
    let endTime: String
    let weekdayType: DayType
    let duration: String
    let status: ScheduleStatus
}

enum ScheduleStatus: String, CaseIterable, Codable{
    case Padding
    case Completed
    case Assinged
}

enum Shift: String, CaseIterable, Codable{
    case Morning
    case Afternoon
    case Evening
}

enum DayType: String, CaseIterable, Codable{
    case Weekday
    case Weekend
}
