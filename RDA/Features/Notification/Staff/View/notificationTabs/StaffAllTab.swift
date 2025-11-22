import SwiftUI

struct StaffAllTab: View {
    @Binding var notifications: [StaffNotificationModel]
    @Binding var allNoticBadge: Int?
    var isLoading: Bool
    @ObservedObject var viewModel: StaffNotificationViewModel
    @State private var selectedNotification: StaffNotificationModel?
    @State private var userRoles: UserRoles = .staff
    
    @StateObject var leaveViewModel = LeaveRequestViewModel()
    @StateObject var permissionViewModel = PermissionViewModel()
    @StateObject var overtimeViewModel: OvertimeRequestViewModel = OvertimeRequestViewModel()

    var body: some View {
        if isLoading {
            VStack{
                NotificationSkeletonView()
            }
        } else {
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
                ScrollView(.vertical, showsIndicators: false) {
                    VStack {
                        ForEach(
                            Array(notifications.enumerated()),
                            id: \.element.notificationID
                        ) { index, notification in
                            Button {
                                Task {
                                    await viewModel.updateNotificationStatus(notificationID: notification.notificationID)
                                }
                                allNoticBadge =
                                    notifications.filter { !$0.isRead }.count
                                selectedNotification = notification
                            } label: {
                                NotificationCard(
                                    description: notification.message,
                                    userName: notification.sender.userName,
                                    userProfile: notification.sender.imageURL
                                        ?? "",
                                    timeStemp: notification.createdAt,
                                    isRead: notification.isRead
                                )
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
                                            .progressViewStyle(
                                                CircularProgressViewStyle()
                                            )
                                            .scaleEffect(0.8)
                                    }
                                    Text(
                                        viewModel.isLoadingMore
                                            ? "Loading..." : "See More"
                                    )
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
                .navigationDestination(item: $selectedNotification) {
                    notification in
                    // Notification detail
                    switch notification.notificationType {
                    case "LEAVE":
                        LeaveDetailRequestView(
                            role: UserRoles.staff,
                            leaveId: notification.relatedEntityId,
                            leaveViewModel: leaveViewModel,
                            isNotification: true
                        )
                    case "PERMISSION":
                        PermissionDetailRequestView(
                            role: UserRoles.staff,
                            permissionId: notification.relatedEntityId,
                            permissionViewModel: permissionViewModel,
                            isNotification: true
                        )
                    case "OVERTIME":
                        OvertimeDetailRequestView(
                            role: "staff",
                            overtimeId: notification.relatedEntityId,
                            overtimeViewModel: overtimeViewModel
                        )
                    default:
                        EmptyView()
                    }
                }
            }
        }
    }
}
