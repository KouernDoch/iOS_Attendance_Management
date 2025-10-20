import Foundation


struct RequestPermissionCardModel: Identifiable {
    let id = UUID()
    var profile: String
    var name: String
    var className: String
    var status: String
    var date: String
    var shiftStatus: String
    var reason: String

}
