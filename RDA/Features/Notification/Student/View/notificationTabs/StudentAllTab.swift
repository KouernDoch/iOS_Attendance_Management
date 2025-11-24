import SwiftUI

struct StudentAllTab: View {
    @Binding var notifications: [StudentNotificationModel]
    @Binding var allNoticBadge: Int?
    var isLoading: Bool
    @ObservedObject var viewModel: StudentNotificationViewModel
    @Binding var selectedNotification: StudentNotificationModel?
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
                        ) { index, notification in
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
                                        viewModel.isLoadingMore ? "Loading..." : "See More"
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
            }
        }
    }
            
}
