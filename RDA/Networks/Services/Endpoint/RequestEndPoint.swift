import Foundation

struct RequestEndPoint {
    static let baseURL = APIEndpoints.baseURL
    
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
}

