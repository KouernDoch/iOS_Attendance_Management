import SwiftUI

struct StudentAllTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var allNoticBadge: Int?
    var isLoading: Bool
    @ObservedObject var viewModel: StudentNotificationViewModel
    @Binding var selectedNotification: StudentNotificationModel?
    @Binding var selectedAnnouncement: StudentNotificationModel?
    @Binding var showAnnouncementSheet: Bool
    @State private var userRoles: UserRoles = .student
    
    var body: some View {
        contentView
    }
    
    @ViewBuilder
    private var contentView: some View {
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
                    LazyVStack {
                        ForEach(
                            Array(notifications.enumerated()),
                            id: \.element.notificationID
                        ) { index, notification in
                            //for special notification cell
                            if notification.notificationType == "ANNOUNCEMENT" {
                                // view for special notification
                                Button {
                                    Task {
                                        await viewModel
                                            .updateNotificationStatus(
                                                notificationID: notification.notificationID
                                            )
                                    }
                                    selectedAnnouncement = notification
                                    showAnnouncementSheet = true
                                } label: {
                                    NotificationCard(
                                        description: notification.message,
                                        userName: notification.sender.userName,
                                        userProfile: notification.sender.imageURL ?? "",
                                        timeStemp: notification.createdAt,
                                        isRead: notification.isRead
                                    )
                                }
                                .onAppear {
                                    if index == notifications.count - 1 &&
                                        viewModel.hasMoreAll &&
                                        !viewModel.isLoadingMore {
                                        Task {
                                            await viewModel.loadMoreAll()
                                        }
                                    }
                                }
                            } else{
                                // for normal notification cell
                                Button {
                                    Task {
                                        await viewModel
                                            .updateNotificationStatus(
                                                notificationID: notification.notificationID
                                            )
                                    }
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
                                .onAppear {
                                    if index == notifications.count - 1 &&
                                        viewModel.hasMoreAll &&
                                        !viewModel.isLoadingMore {
                                        Task {
                                            await viewModel.loadMoreAll()
                                        }
                                    }
                                }
                            }
                        }
                        if viewModel.isLoadingMore {
                            NotificationSkeletonLoadMoreView()
                        }
                    }
                }
                .refreshable {
                    await viewModel.fetchAll()
                }
            }
        }
    }
}
