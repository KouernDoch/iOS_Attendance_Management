//
//  NotificationLeave.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//
import SwiftUI

struct NotificationLeaveDetail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var role: UserRoles
    var notificationRelateId: String = ""
    @StateObject var viewModel = NotificationLeaveDetailViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    if viewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else if let leaveDetail = viewModel.leaveDetail {
                        VStack(spacing: 18) {
                            CustomToolBarProfile(
                                geometry: geometry,
                                fullname: leaveDetail.appUser?.fullName ?? "",
                                studentClass: leaveDetail.appUser?.className ?? "PVH",
                                status: Status(rawValue: leaveDetail.statusType) ?? .pending,
                                imageUrl: leaveDetail.appUser?.userInfo.imageURL ?? ""
                            )
                            Divider()
                            VStack(alignment:.leading, spacing: 20){
                                Text(
                                    languageManager
                                        .localizedString(
                                            forKey: "Request Information"
                                        )
                                )
                                .font(
                                    .custom(
                                        languageManager.getFont(),
                                        size: UIFont
                                            .preferredFont(
                                                forTextStyle: .headline
                                            ).pointSize
                                    )
                                )
                                .foregroundStyle(.prime)
                                .bold()
                                
                                FieldView(
                                    labelName: "Shift Type",
                                    text: leaveDetail.shiftType
                                )
                                
                                HStack{
                                    DateView(
                                        label: "Start Date",
                                        selectedDate: leaveDetail.startedDate
                                    )
                                    DateView(
                                        label: "End Date",
                                        selectedDate: leaveDetail.endedDate
                                    )
                                }
                                
                                TextEditField(
                                    label: "Reason For Leave",
                                    briefReasonPlaceholder: leaveDetail.reason,
                                    briefReason: .constant(""),
                                    isViewOnly: true,
                                    height: 180
                                )
                                
                                // Admin reject reason (only when rejected and response exists)
                                if Status(rawValue: leaveDetail.statusType) == .rejected,
                                   let adminReason = leaveDetail.adminResponseDTO?.responseDialog,
                                   !adminReason.isEmpty {
                                    TextEditField(
                                        label: "Admin Response",
                                        briefReasonPlaceholder: adminReason,
                                        briefReason: .constant(""),
                                        isViewOnly: true,
                                        height: 140
                                    )
                                }
                            }
                            .padding()
                            .padding(.top,20)
                            .background(.whi)
                            .cornerRadius(15)
                        }
                        .padding()
                    } else if let error = viewModel.errorMessage {
                        VStack {
                            Text("Error loading leave")
                                .foregroundStyle(.error)
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.backward")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.primary)
                                .padding(8)
                                .background(Color.clear)
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Leave Detail")
                            .bold()
                    }
                }
                .task {
                    switch role {
                    case .admin:
                        await viewModel.getAdminLeaveNotificationDetail(notificationID: notificationRelateId)
                    default:
                        await viewModel.getLeaveNotificationDetail(notificationID: notificationRelateId)
                    }
                }
            }
        }
    }
}
