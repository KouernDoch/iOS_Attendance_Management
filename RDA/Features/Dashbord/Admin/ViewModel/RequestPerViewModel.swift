

import Foundation

class RequestPermissionViewModel: ObservableObject {
    @Published var requestList: [RequestPermissionCardModel] = []
    
    init () {
        data()
    }
    
    func data() {
        requestList = [
            RequestPermissionCardModel(profile: "student4", name: "San Simaneth", className: "Class PVH", status: "Late", date: "11-11-2025", shiftStatus: "Morning", reason: "Dear teacher , My name is Sou Phallin . I would like to ask permission for being late today because my motorcycle is broken . Thank teacher"),
            RequestPermissionCardModel(profile: "student4", name: "Morng Many", className: "Class PVH", status: "Late", date: "11-11-2025", shiftStatus: "Morning", reason: "Dear teacher , My name is Sou Phallin . I would like to ask permission for being late today because my motorcycle is broken . Thank teacher"),
            RequestPermissionCardModel(profile: "student4", name: "Y Seavmey", className: "Class PVH", status: "Late", date: "11-11-2025", shiftStatus: "Morning", reason: "Dear teacher , My name is Sou Phallin . I would like to ask permission for being late today because my motorcycle is broken . Thank teacher")
        ]
    }
}
