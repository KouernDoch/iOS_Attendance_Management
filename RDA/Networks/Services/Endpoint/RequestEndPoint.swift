import Foundation

struct RequestEndPoint {
    static let baseURL = APIEndpoints.baseURL
    
    
    // student request url overtime
    static var overtimeMyOvertime: String {
        return "\(baseURL)/overtime/my-overtime?page=1&size=10&direction=ASC"
    }
    
    static func overtimeById(overtimeId: String) -> String {
        return "\(baseURL)/overtime/overtime-request/\(overtimeId)"
    }
    
    static func createOvertime() -> String {
        return "\(baseURL)/overtime/overtime-request"
    }
    
    static func updateOvertime(overtimeId: String) -> String {
        return "\(baseURL)/overtime/overtime-request/\(overtimeId)"
    }
    
    static func deleteOvertime(overtimeId: String) -> String {
        return "\(baseURL)/overtime/overtime-request/\(overtimeId)"
    }
    
    
    // staff request url overtime
    static var staffMyOvertime: String {
        return "\(baseURL)/standby-instructor/my-overtime?page=1&size=10&direction=ASC"
    }
    
    static func staffOvertimeById(staffId: String) -> String {
        return "\(baseURL)/standby-instructor/\(staffId)"
    }
    
    static func createStaffOvertime() -> String {
        return "\(baseURL)/standby-instructor/instructor-overtime-standby"
    }
   
    static func updateStaffOvertime(staffId: String) -> String {
        return "\(baseURL)/standby-instructor/instructor-overtime-standby/\(staffId)"
    }
    
    static func deleteStaffOvertime(staffId: String) -> String {
        return "\(baseURL)/standby-instructor/instructor-overtime-standby/\(staffId)"
    }
    
}

