import Foundation

enum APIEndpoints {
    static let baseURL = "http://96.9.81.187:9091/api/v1"
    
    static var login: String{
        return "\(baseURL)/auths/login"
    }
    static var refreshToken: String{
        return "\(baseURL)/auths/refresh-token"
    }
    static var logout: String{
        return "\(baseURL)/auths/logout"
    }
    static var forgotPassword: String{
        return "\(baseURL)/auths/forgot-password"
    }
    static var verifyOTP: String{
        return "\(baseURL)/auths/verify-otp"
    }
    static var resetPassword: String{
        return "\(baseURL)/auths/reset-password"
    }
    static var changePassword: String{
        return "\(baseURL)/auths/change-password"
    }
    static var userInfo: String{
        return "\(baseURL)/auths/user-info"
    }
    static var verifyPINCode: String{
        return "\(baseURL)/auths/verify-pin"
    }
    static var createPINCode: String{
        return "\(baseURL)/auths/create-pin"
    }
    static var updatePINCode: String{
        return "\(baseURL)/auths/update-pin"
    }
    static var checkPINStatus: String{
        return "\(baseURL)/auths/get-pin"
    }
    
    // Rule
    static func getAllRule(role: String, page: Int)-> String{
        return "\(baseURL)/rule?page=\(page)&size=5&direction=DESC&ruleOf=\(role)"
    }
    static func createRule(ruleFor: String)-> String{
        return "\(baseURL)/admin/rule?ruleFor=\(ruleFor)"
    }
    static func deleteRule(ruleId: String)-> String{
        return "\(baseURL)/admin/rule/\(ruleId)"
    }
    static func updateRule(ruleId: String,ruleFor: String )-> String{
        return "\(baseURL)/admin/rule/\(ruleId)?ruleFor=\(ruleFor)"
    }
    
    static func createCenter() -> String{
        return "\(baseURL)/center"
    }
    static func exportExcel(
            month: Int,
            role: String,
            classId: String? = nil,
            status: String? = nil
    ) -> String {
        var urlString = "\(baseURL)/attendance/export?month=\(month)&role=\(role)"
        
        if let classId = classId {
            urlString += "&classId=\(classId)"
        }
        
        if let status = status {
            urlString += "&status=\(status)"
        }
        
        return urlString
    }
    static func getSchedule(
            page: Int,
            size: Int = 10,
            month: Int? = nil,
            year: Int? = nil,
            startDate: String? = nil,
            endDate: String? = nil,
            status: String? = nil,
            isWeekday: Bool? = nil,
            direction: String = "ASC"
    ) -> String {
        var components = URLComponents(string: "\(baseURL)/standby-instructor/overtime/month")!
        
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "size", value: "\(size)"),
            URLQueryItem(name: "direction", value: direction)
        ]
        
        if let month = month {
            queryItems.append(URLQueryItem(name: "month", value: "\(month)"))
        }
        if let year = year {
            queryItems.append(URLQueryItem(name: "year", value: "\(year)"))
        }
        if let startDate = startDate {
            queryItems.append(URLQueryItem(name: "startDate", value: startDate))
        }
        if let endDate = endDate {
            queryItems.append(URLQueryItem(name: "endDate", value: endDate))
        }
        if let status = status {
            queryItems.append(URLQueryItem(name: "status", value: status))
        }
        if let isWeekday = isWeekday {
            queryItems.append(URLQueryItem(name: "isWeekday", value: "\(isWeekday)"))
        }
        
        components.queryItems = queryItems
        
        return components.url?.absoluteString ?? ""
    }
    // notification end-point
    static func notification(page: Int)-> String{
        return "\(baseURL)/notification?filter=ALL&page=\(page)&size=10"
    }

    static func myRequestNotification(page: Int) -> String {
        return "\(baseURL)/notification?filter=MY_REQUEST&page=\(page)&size=10"
    }

    static func leaveNotification(page: Int)-> String{
        return "\(baseURL)/notification?filter=LEAVE&page=\(page)&size=10"
    }

    static func permissionNotification(page: Int)-> String{
        return "\(baseURL)/notification?filter=PERMISSION&page=\(page)&size=10"
    }

    static func overtimeNotification(page: Int)-> String{
        return "\(baseURL)/notification?filter=OVERTIME&page=\(page)&size=10"
    }
    static func updateNotificationStatus(notificationID: String) -> String {
        return "\(baseURL)/notification/\(notificationID)/read"
    }
    static func updateNotificationStatusAll() -> String {
        return "\(baseURL)/notification/read-all"
    }
    // notification end-point admin
    static func adminNotification(page: Int)-> String{
        return "\(baseURL)/admin/notification?filter=ALL&page=\(page)&size=10"
    }
    static func adminLeaveNotification(page: Int)-> String{
        return "\(baseURL)/admin/notification?filter=LEAVE&page=\(page)&size=10"
    }
    static func adminPermissionNotification(page: Int)-> String{
        return "\(baseURL)/admin/notification?filter=PERMISSION&page=\(page)&size=10"
    }
    static func adminOvertimeNotification(page: Int)-> String{
        return "\(baseURL)/admin/notification?filter=OVERTIME&page=\(page)&size=10"
    }

    // home screen student
    static var attendanceStatistics: String{
        return "\(baseURL)/auths/user-info"
    }
    static func StandbyInstructor(
        month: Int,
        year: Int,
        page: Int = 1,
        size: Int = 10,
        direction: String = "ASC"
    ) -> String{
        return "\(baseURL)/standby-instructor/overtime/month?month=\(month)&year=\(year)&page=\(page)&size=\(size)&direction=\(direction)"
    }
    static var StandbyInstructorByID: String{
        return "\(baseURL)/standby-instructor"
    }
    static var statistic: String{
        return "\(baseURL)/attendance/statistics"
    }
    
    static func updateCompleteOverTime(
        standByInstructorId: String
    ) -> String{
        return "\(baseURL)/standby-instructor/instructor-overtime-standby/\(standByInstructorId)/completion"
    }
    
    // check in and checkout end point
    static var checkin: String{
        return "\(baseURL)/attendanceV2/checkin"
    }
    static var checkout: String{
        return "\(baseURL)/attendanceV2/checkout"
    }
    static var getAttendanceToday: String {
        return "\(baseURL)/attendanceV2/today"
    }
    
//     homescreen admin
    static func totayRequestPermission(page: Int, size: Int)-> String {
        return "\(baseURL)/admin/permission/today-permission?page=\(page)&size=\(size)"
    }
    static func getAllClass()-> String {
        return "\(baseURL)/class"
    }
    
    // leave notification detail
    static func leaveNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/leave/\(notificationID)"
    }
    
    // permission notification detail
    static func permissionNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/permission/\(notificationID)"
    }
    
    // overtime notification details
    static func staffOvertimeNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/standby-instructor/detail/\(notificationID)"
    }
    static func studentOvertimeNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/overtime/overtime-request/\(notificationID)"
    }
    static func adminOvertimeNotificationDetail(notificationID: String) -> String {
        return "\(baseURL)/admin/notification/\(notificationID)"
    }
    
}
