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
    
    static var leaveNotification: String{
        return "\(baseURL)/notification?filter=LEAVE"
    }
    
    static var permissionNotification: String{
        return "\(baseURL)/notification?filter=PERMISSION"
    }
    
    static var overtimeNotification: String{
        return "\(baseURL)/notification?filter=OVERTIME"
    }
}
