import SwiftUI

struct StudentAllTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var allNoticBadge: Int?
    var isLoading: Bool
    @ObservedObject var viewModel: StudentNotificationViewModel
    @State private var selectedNotification: StudentNotificationModel?
    @State private var userRoles: UserRoles = .student
    
    @StateObject var leaveViewModel = LeaveRequestViewModel()
    @StateObject var permissionViewModel = PermissionViewModel()
    @StateObject var overtimeViewModel: OvertimeRequestViewModel = OvertimeRequestViewModel()
    
    var body: some View {
        if isLoading {
            VStack{
                NotificationSkeletonView()
            }
        }else {
            if notifications.isEmpty {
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
            } else {
                ScrollView(.vertical, showsIndicators:  false){
                    VStack{
                        ForEach(
                            Array(notifications.enumerated()),
                            id: \.element.notificationID
                        ) { index,notification in
                            Button {
                                Task {
                                    await viewModel.updateNotificationStatus(notificationID: notification.notificationID)
                                }
                                allNoticBadge = notifications.filter { !$0.isRead }.count
                                selectedNotification = notification
                            } label: {
                                NotificationCard(
                                    description: notification.message,
                                    userName: notification.sender.userName,
                                    userProfile: notification.sender.imageURL ?? "",
                                    timeStemp: notification.createdAt,
                                    isRead: notification.isRead
                                )
//                                .shimmer()
                            }
                        }
                        
                        // See More button
                        if viewModel.hasMoreAll {
                            Button {
                                Task {
                                    await viewModel.loadMoreAll()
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
                    allNoticBadge = notifications.filter { !$0.isRead }.count
                }
                .navigationDestination(item: $selectedNotification) { notification in
                    // Notification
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
                            overtimeViewModel: overtimeViewModel,
                        )
                    default:
                        EmptyView()
                    }
                    
                }
            }
        }
    }
}
