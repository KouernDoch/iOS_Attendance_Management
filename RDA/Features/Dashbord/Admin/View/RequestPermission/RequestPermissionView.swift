
import SwiftUI

struct RequestPermissionCardView: View {
    
    @Environment(\.colorScheme) var colorScheme
    
    var geo: GeometryProxy
    var role: UserRoles
    
    var permission: TodayRequestPerModelItem
    
    var body: some View {
        VStack{
            requestPermissionCard(
                geo: geo,
                profile: permission.appUser.userInfo.image_url ?? "profile_avatar",
                name: permission.appUser.fullName,
                className: permission.appUser.email,
                status: permission.categoryType?.rawValue ?? "",
                date: permission.requestDate,
                shiftStatus: permission.shift.rawValue,
                reason: permission.reason ?? "",
                colorScheme: colorScheme,
                categoryColor: permission.categoryType?.color ?? Color(.yellow)
            )

        }

    }
}
