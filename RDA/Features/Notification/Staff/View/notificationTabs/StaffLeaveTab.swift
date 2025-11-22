import SwiftUI

struct StaffLeaveTab: View {
    @Binding var notifications: [StaffNotificationModel]
    @Binding var leaveNoticBadge: Int?
    @ObservedObject var viewModel: StaffNotificationViewModel
    @State private var selectedNotification: StaffNotificationModel?
    @State private var userRoles: UserRoles = .staff
    
    @StateObject var leaveViewModel = LeaveRequestViewModel()
    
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
                            leaveNoticBadge = notifications.filter { !$0.isRead }.count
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
                    if viewModel.hasMoreLeave {
                        Button {
                            Task {
                                await viewModel.loadMoreLeave()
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
                leaveNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .onChange(of: notifications) { oldValue, newValue in
                leaveNoticBadge = notifications.filter { !$0.isRead }.count
            }
            .navigationDestination(item: $selectedNotification) { notification in
                // Leave detail view
                LeaveDetailRequestView(
                    role: UserRoles.staff,
                    leaveId: notification.relatedEntityId,
                    leaveViewModel: leaveViewModel,
                    isNotification: true
                )
            }
        }
    }
}
