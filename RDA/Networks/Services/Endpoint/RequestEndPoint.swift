import Foundation

struct RequestEndPoint {
    static let baseURL = APIEndpoints.baseURL
    
    
    // student request url overtime
    static func overtimeMyOvertime(page: Int,month: String?) -> String {
        return "\(baseURL)/overtime/my-overtime?page=\(page)&size=10&direction=DESC&month=\(month ?? "")"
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
    static func staffMyOvertime(page: Int,month: String?) -> String {
        return "\(baseURL)/standby-instructor/my-overtime?page=\(page)&size=10&direction=DESC&month=\(month ?? "")"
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

