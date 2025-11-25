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
    static func getAllRule(role: String)-> String{
        return "\(baseURL)/rule?page=1&size=10&direction=DESC&ruleOf=\(role)"
    }
    static func createRule(ruleFor: String)-> String{
        return "\(baseURL)/admin/rule?ruleFor=\(ruleFor)"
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
    static func getSchedule()-> String{
        return "\(baseURL)/standby-instructor/overtime/21-11-2025?page=1&size=10&direction=ASC"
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
        size: Int = 40,
        direction: String = "DESC"
    ) -> String{
        return "\(baseURL)/standby-instructor/overtime/month?month=\(month)&year=\(year)&page=\(page)&size=\(size)&direction=\(direction)"
    }
    static var StandbyInstructorByID: String{
        return "\(baseURL)/standby-instructor"
    }
    static var statistic: String{
        return "\(baseURL)/attendance/statistics"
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
}
