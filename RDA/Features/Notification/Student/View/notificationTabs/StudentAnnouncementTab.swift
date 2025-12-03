import SwiftUI

struct StudentAnnouncementTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var announcementNoticBadge: Int?
    @ObservedObject var viewModel: StudentNotificationViewModel
    @Binding var selectedAnnouncement: StudentNotificationModel?
    @Binding var showAnnouncementSheet: Bool
    @State private var userRoles: UserRoles = .student
    
    var body: some View {
        contentView
    }
    
    @ViewBuilder
    private var contentView: some View {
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
                LazyVStack{
                    ForEach(
                        Array(notifications.enumerated()),
                        id: \.element.notificationID
                    ) { index, notification in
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
                                viewModel.hasMoreAnnouncement &&
                                !viewModel.isLoadingMore {
                                Task {
                                    await viewModel.loadMoreAnnouncement()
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

