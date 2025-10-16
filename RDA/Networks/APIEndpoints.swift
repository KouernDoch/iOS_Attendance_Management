import Foundation

enum APIEndpoints {
    static let baseURL = "http://96.9.81.187:8080/api/v1"

    static var login: String{
        return "\(baseURL)//auths/login"
    }
}
