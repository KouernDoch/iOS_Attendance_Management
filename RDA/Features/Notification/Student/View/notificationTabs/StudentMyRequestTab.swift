import SwiftUI

struct StudentMyRequestTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var myReqNoticBadge: Int?
    @ObservedObject var viewModel: StudentNotificationViewModel
    @State private var selectedNotification: StudentNotificationModel?
    @State private var userRoles: UserRoles = .student
    
    @StateObject var leaveViewModel = LeaveRequestViewModel()
    @StateObject var permissionViewModel = PermissionViewModel()
    @StateObject var overtimeViewModel: OvertimeRequestViewModel = OvertimeRequestViewModel()
    
    var body: some View {
        if notifications.isEmpty{
            ScrollView {
                VStack {
                    Spacer(minLength: 150)
                    NoneNotification()
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            }
            .refreshable {
                await viewModel.fetchAll()
            }
        }else{
            ScrollView(.vertical, showsIndicators: false){
                VStack{
                    ForEach(
                        Array(notifications.enumerated()),
                        id: \.element.notificationID
                    ) { index, notification in
                        Button {
                            Task {
                                await viewModel.updateNotificationStatus(notificationID: notification.notificationID)
                            }
                            myReqNoticBadge = notifications
                                .filter { !$0.isRead }.count
                            selectedNotification = notification
                        } label: {
                            NotificationCard(
                                description: notification.message,
                                userName: notification.sender.userName,
                                userProfile: notification.sender.imageURL ?? "",
                                timeStemp: notification.createdAt,
                                isRead: notification.isRead
                            )
                        }
                    }
                    
                    // See More button
                    if viewModel.hasMoreMyRequest {
                        Button {
                            Task {
                                await viewModel.loadMoreMyRequest()
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoadingMore {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle())
                                        .scaleEffect(0.8)
                                }
                                Text(viewModel.isLoadingMore ? "Loading..." : "See More")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.blue)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .disabled(viewModel.isLoadingMore)
                    }
                }
            }
            .refreshable {
                await viewModel.fetchAll()
            }
            .onAppear {
                myReqNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) { oldValue, newValue in
                myReqNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification) { notification in
                // datil my request 
                switch notification.notificationType {
                case "LEAVE":
                    LeaveDetailRequestView(
                        role: UserRoles.student,
                        leaveId: notification.relatedEntityId,
                        leaveViewModel: leaveViewModel,
                        isNotification: true
                    )
                case "PERMISSION":
                    PermissionDetailRequestView(
                        role: UserRoles.student,
                        permissionId: notification.relatedEntityId,
                        permissionViewModel:    permissionViewModel,
                        isNotification: true
                    )
                case "OVERTIME":
                    OvertimeDetailRequestView(
                        role: "student",
                        overtimeId: notification.relatedEntityId,
                        overtimeViewModel: overtimeViewModel)
                default:
                    EmptyView()
                }
            }
        }
    }
}

