
import SwiftUI

struct RequestPermissionCardView: View {
    
    @Environment(\.colorScheme) var colorScheme
    
    var geo: GeometryProxy
    var role: UserRoles
    
    let permission: TodayRequestPerModelItem
    
    var body: some View {
        VStack{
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

        }

    }
}
