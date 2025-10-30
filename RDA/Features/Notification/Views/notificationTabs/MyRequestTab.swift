import SwiftUI

struct MyRequestTab: View {
    let notifications: [NotificationModel]
    @Binding var myReqNoticBadge: Int?
    @State private var selectedNotification: NotificationModel?
    @State private var userRoles: UserRoles = .student
    
    var body: some View {
        if notifications.isEmpty{
            NoneNotification()
        }else{
            ScrollView(.vertical){
                LazyVStack(){
                    ForEach(notifications) { notification in
                        Button{
                           // call update status api
                            selectedNotification = notification
                        }label: {
                            NotificationCard(
                                description: notification.description,
                                userName: notification.userName,
                                userProfile: notification.userProfile,
                                timeStemp: notification.timeStemp,
                                isRead: notification.isRead
                            )
                        }
                    }
                }
                .onChange(of: notifications) { oldValue, newValue in
                    myReqNoticBadge = notifications.count
                }
                .navigationDestination(item: $selectedNotification, destination: { _ in
                    PermissionDetailRequestView(role: UserRoles.admin, permissionViewModel: PermissionViewModel())
                })
            }
        }
    }
}

