import SwiftUI

struct AdminPermissionTab: View {
    @Binding var notifications: [AdminNotificationModel]
    @Binding var permissionNoticBadge: Int?
    @ObservedObject var viewModel: AdminNotificationViewModel
    @State private var selectedNotification: AdminNotificationModel?
    @State private var userRoles: UserRoles = .admin
    
    @StateObject var permissionViewModel = PermissionViewModel()

    var body: some View {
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
                VStack{
                    ForEach(
                        Array(notifications.enumerated()),
                        id: \.element.notificationID
                    ) { index, notification in
                        Button {
                            Task {
                                await viewModel.updateNotificationStatus(notificationID: notification.notificationID)
                            }
                            permissionNoticBadge =
                                notifications.filter { !$0.isRead }.count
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
                    if viewModel.hasMorePermission {
                        Button {
                            Task {
                                await viewModel.loadMorePermission()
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
                permissionNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) {
                permissionNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification) {
                notification in
                // Permission
                PermissionDetailRequestView(
                    role: UserRoles.admin,
                    permissionId: notification.relatedEntityId ?? "",
                    permissionViewModel: permissionViewModel,
                    isNotification: true
                )
            }
        }

    }
}
