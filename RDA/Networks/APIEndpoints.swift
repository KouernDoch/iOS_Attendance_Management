import Foundation

enum APIEndpoints {
    static let baseURL = "http://96.9.81.187:9091/api/v1"

    static var login: String{
        return "\(baseURL)/auths/login"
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
    
    // home screen
    static var attendanceStatistics: String{
        return "\(baseURL)/auths/user-info"
    }
    static var StandbyInstructor: String{
        return "\(baseURL)/standby-instructor/overtime/month?month=11&year=2025&page=1&size=10&direction=ASC"
    }
    static var StandbyInstructorByID: String{
        return "\(baseURL)/standby-instructor"
    }
    static var studentStatistic: String{
        return "\(baseURL)/attendance/statistics"
    }
}
