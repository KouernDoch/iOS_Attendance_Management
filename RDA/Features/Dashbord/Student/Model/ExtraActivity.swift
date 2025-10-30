
import Foundation

struct ExtraActivity: Identifiable {
    var id = UUID()
    
    let date: String
    let instructorName: String
    let attendee: Int
    let overtimeType: String
}


struct Overtime: Identifiable {
    var id = UUID()
    
    let studentName: String
    let studetClass: String
    let startTime: String
    let endTime: String
    let duration: String
}
