
import SwiftUI

struct RequestPermissionCardView: View {
    
    @Environment(\.colorScheme) var colorScheme
    
//    @StateObject var todayRequestPerViewModel = TodayRequestPerViewModel()
    
////    @StateObject var mockDataViewModel: MockDataViewModel = MockDataViewModel()
//    @StateObject var viewModel = RequestPermissionViewModel()
//    @StateObject var adminPermissionViewModel: AdminPermissionViewModel = AdminPermissionViewModel()
    var geo: GeometryProxy
    var role: UserRoles
    
    let permission: TodayRequestPerModelItem
    
    var body: some View {
        VStack{
//            ForEach(todayRequestPerViewModel.todayRequestPerModelItem) { permission in
//                NavigationLink(
//                    destination: PermissionDetailView(
//                        role: UserRoles.admin,
//                        permissionId: permission.permissionId,
//                        adminPermissionViewModel: adminPermissionViewModel
//                    )
//                ){
            
                    requestPermissionCard(
                        geo: geo,
                        profile: permission.appUser.userInfo.imageUrl ?? "profile_avatar",
                        name: permission.appUser.fullName,
                        className: permission.appUser.email,
                        status: permission.categoryType.rawValue,
                        date: permission.requestDate,
                        shiftStatus: permission.shift.rawValue,
                        reason: permission.reason,
                        colorScheme: colorScheme,
                        categoryColor: permission.categoryType.color
                    )
//                }
//            }
        }
//        .task {
//            await todayRequestPerViewModel.fetchTodayRequestPermission(page: 1, size: 10)
//        }
        

        

//        VStack{
//            Text("Test: \(todayRequestPerViewModel.todayRequestPerModelItem.first?.appUser.fullName ?? "Unknown")")
//        }
    }
}
