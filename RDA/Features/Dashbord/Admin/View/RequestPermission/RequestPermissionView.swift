
import SwiftUI

struct RequestPermissionCardView: View {
    
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject var mockDataViewModel: MockDataViewModel = MockDataViewModel()
    @StateObject var viewModel = RequestPermissionViewModel()
    
    var geo: GeometryProxy
    var role: UserRoles
    
    var body: some View {
        
        ForEach(viewModel.requestList) { permission in
            NavigationLink(
                destination: PermissionDetailView(role: UserRoles.admin, mockPermissionDetailData: mockDataViewModel)
            ){
                requestPermissionCard(geo: geo, profile: permission.profile, name: permission.name, className: permission.className, status: permission.status, date: permission.date, shiftStatus: permission.shiftStatus, reason: permission.reason, colorScheme: colorScheme)
            }
        }
    }
}
