import Foundation

enum AttendanceEndPoints {
    static let baseURL = APIEndpoints.baseURL
    
    static func getAttendance(
        page: Int = 1,
        size: Int = 10,
        month: String? = nil,
        attendanceFilter: String? = nil
    ) -> String {
        var components = URLComponents(string: "\(baseURL)/attendance")!
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "size", value: "\(size)")
        ]
        
        if let month = month {
            queryItems.append(URLQueryItem(name: "month", value: month))
        }
        
        if let filter = attendanceFilter {
            queryItems.append(URLQueryItem(name: "attendanceFilter", value: filter))
        }
        
        components.queryItems = queryItems
        return components.url?.absoluteString ?? "\(baseURL)/attendance?page=\(page)&size=\(size)"
    }
    
    // Admin endpoints  
    static func getAllAttendance(
        page: Int = 1,
        size: Int = 30,
        role: String? = nil,
        classId: String? = nil,
        attendanceStatus: String? = nil,
        fromDate: String? = nil,
        toDate: String? = nil,
        date: String? = nil,
        name: String? = nil
    ) -> String {
        var components = URLComponents(string: "\(baseURL)/attendanceV2/admin/all")!
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "size", value: "\(size)")
        ]
        
        if let role = role {
            queryItems.append(URLQueryItem(name: "role", value: role))
        }
        
        if let classId = classId {
            queryItems.append(URLQueryItem(name: "classId", value: classId))
        }
        
        if let attendanceStatus = attendanceStatus {
            queryItems.append(URLQueryItem(name: "attendanceStatus", value: attendanceStatus))
        }
        
        if let fromDate = fromDate {
            queryItems.append(URLQueryItem(name: "fromDate", value: fromDate))
        }
        
        if let toDate = toDate {
            queryItems.append(URLQueryItem(name: "toDate", value: toDate))
        }
        
        if let date = date {
            queryItems.append(URLQueryItem(name: "date", value: date))
        }
        
        if let name = name {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }
        
        components.queryItems = queryItems
        return components.url?.absoluteString ?? "\(baseURL)/attendanceV2/admin/all"
    }
    
    static func adminSwipeCheckIn (userId : String,attendanceId : String) -> String {
        return "\(baseURL)/admin/checkin-for-user?user-id=\(userId)&attendance-id=\(attendanceId)"
    }
        
    static func adminSwipeCheckOut (userId : String, attendanceId : String) -> String {
        return "\(baseURL)/admin/checkout-for-user?user-id=\(userId)&attendance-id=\(attendanceId)"
    }
    static func allClasses ()-> String {
        return "\(baseURL)/class"
    }
}
