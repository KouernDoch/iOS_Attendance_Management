import Foundation

struct RequestEndPoint {
    static let baseURL = APIEndpoints.baseURL
    
    static var overtimeMyOvertime: String {
        return "\(baseURL)/overtime/my-overtime?page=1&size=10&direction=ASC"
    }
}
