//
//  NotificationPermissionDetail.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//
import SwiftUI

struct NotificationPermissionDetail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Reason"
    var role: UserRoles
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    
    var timeLabel: String {
        switch viewModel.permissionDetail?.categoryType ?? "" {
        case "":
            return "Time"
        case "Late":
            return "Checked In Time"
        case "Leave Early":
            return "Leave Time"
        case "Go outside":
            return "Arrived Time"
        default:
            return "00:00"
        }
    }
    
    var status : Status = .pending
    var notificationRelateId: String = ""
    @StateObject var viewModel = NotificationPermissionDetailViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    if viewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                        VStack(spacing: 18) {
                            CustomToolBarProfile(
                                geometry: geometry,
                                fullname: viewModel.permissionDetail?.appUser?.fullName ?? "",
                                studentClass: viewModel.permissionDetail?.appUser?.className ?? "PVH",
                                status: viewModel.permissionDetail?.status ?? .pending, imageUrl: viewModel.permissionDetail?.appUser?.userInfo.imageURL ?? "")
                            Divider()
                            VStack(alignment:.leading, spacing: 20){
                                Text(languageManager.localizedString(forKey: "Request Information"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .foregroundStyle(.prime)
                                    .bold()
                                HStack{
                                    DateView(label: "Date", selectedDate: viewModel.permissionDetail?.requestDate ?? " ", iconUrl: "calendar")
                                    DateView(label: "Time", selectedDate: viewModel.permissionDetail?.requestTime.toAMPM() ?? "", iconUrl: "clock.arrow.circlepath")
                                }
                                HStack{
                                    DurationLabel(duration: viewModel.permissionDetail?.categoryType.toReadableTitle() ?? " ", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                                }
                                HStack{
                                    FieldView(labelName: "Shift", text: (viewModel.permissionDetail?.shift ?? .defaultValue).rawValue)
                                }
                                
                                TextEditField(label: reasonType, briefReasonPlaceholder: viewModel.permissionDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true)
                                
                                // Admin reject reason (only when rejected and response exists)
                                if viewModel.permissionDetail?.status == .rejected,
                                   let adminReason = viewModel.permissionDetail?.adminResponseDTO?.responseDialog,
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
                            .padding(.top, 20)
                            .background(.whi)
                            .cornerRadius(15)
                            
                            Spacer()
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
                                .foregroundStyle(Color.primary)
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Leave Detail")
                            .bold()
                    }
                }
                .task {
                    await viewModel
                        .getPermissionNotificationDetail(notificationID: notificationRelateId)
                }
            }
        }
    }
}

#Preview {
    NavigationStack{
        NotificationPermissionDetail(
            role: UserRoles.admin,
            notificationRelateId: ""
        )
            .environmentObject(LanguageManager.shared)
    }
}
