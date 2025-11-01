
import SwiftUI

struct RequestPermissionCardView: View {
    
    @Environment(\.colorScheme) var colorScheme
    
    let requestPermission: [RequestPermissionCardModel] = [
        .init(profile: "student4", name: "San Simaneth", className: "Class PVH", status: "Late", date: "11-11-2025", shiftStatus: "Morning", reason: "Dear teacher , My name is Sou Phallin . I would like to ask permission for being late today because my motorcycle is broken . Thank teacher"),
        .init(profile: "student4", name: "Morng Many", className: "Class PVH", status: "Late", date: "11-11-2025", shiftStatus: "Morning", reason: "Dear teacher , My name is Sou Phallin . I would like to ask permission for being late today because my motorcycle is broken . Thank teacher"),
        .init(profile: "student4", name: "Y Seavmey", className: "Class PVH", status: "Late", date: "11-11-2025", shiftStatus: "Morning", reason: "Dear teacher , My name is Sou Phallin . I would like to ask permission for being late today because my motorcycle is broken . Thank teacher"),
    ]
    @StateObject var mockDataViewModel: MockDataViewModel = MockDataViewModel()
    var geo: GeometryProxy
    var role: UserRoles
    
    var body: some View {
        
        ForEach(requestPermission) { permission in
            NavigationLink(
                destination: PermissionDetailView(role: UserRoles.admin, mockPermissionDetailData: mockDataViewModel)
            ){
                requestPermissionCard(geo: geo, profile: permission.profile, name: permission.name, className: permission.className, status: permission.status, date: permission.date, shiftStatus: permission.shiftStatus, reason: permission.reason, colorScheme: colorScheme)
            }
        }
    }
}
