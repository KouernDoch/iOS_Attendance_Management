//
//  LeaveDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/30/25.
//

//
//  PermissionDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI


struct LeaveDetailView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Leave Request"
    var reasonType: String = "Brief Reason"
    var role: UserRoles
    var status : Status = .rejected
    var color: Color {
        switch status {
        case .approved:
            return .prime
        case .rejected:
            return .error
        case .pending:
            return .warning
        }
    }
    var leaveId: String = ""
    @ObservedObject var adminLeaveViewModel: AdminLeaveRequestViewModel
    
    var durationText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let start = formatter.date(from: adminLeaveViewModel.adminLeaveDetailResponse?.startedDate ?? ""),
              let end = formatter.date(from: adminLeaveViewModel.adminLeaveDetailResponse?.endedDate ?? "") else {
            return "Invalid"
        }
        
        let calendar = Calendar.current
        let diff = calendar.dateComponents([.day, .hour], from: start, to: end)
        
        if let days = diff.day, days > 0 {
            return "\(days) day\(days == 1 ? "" : "s")"
        } else if let hours = diff.hour, hours > 0 {
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        } else {
            return "2 Hours"
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: adminLeaveViewModel.adminLeaveDetailResponse?.appUser.fullName ?? "NANI", studentClass: adminLeaveViewModel.adminLeaveDetailResponse?.appUser.className ?? "PVH", status: adminLeaveViewModel.adminLeaveDetailResponse?.statusType ?? .pending, imageUrl : adminLeaveViewModel.adminLeaveDetailResponse?.appUser.userInfo.imageURL ?? "https://i.pinimg.com/736x/75/29/93/7529939a5645116bfbd9044ed049ff37.jpg")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            HStack{
                                Text(requestDetailType)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .foregroundStyle(.prime)
                                Spacer()
                            }
                            Divider()
                            
                            HStack{
                                DateView(label: "Start Date", selectedDate: adminLeaveViewModel.adminLeaveDetailResponse?.startedDate ?? "", iconUrl: "calendar")
                                DateView(label: "End Date", selectedDate: adminLeaveViewModel.adminLeaveDetailResponse?.endedDate ?? "", iconUrl: "calendar")
//                                DateView(label: "Time", selectedDate: adminLeaveViewModel.adminLeaveDetailResponse?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                                
                            }
                            HStack{
                                DurationLabel(duration: durationText, isViewOnly: true)
                                FieldView(labelName: "Shift", text:adminLeaveViewModel.adminLeaveDetailResponse?.shiftType ?? "")
                            }
//                            DurationLabel(duration: mockLeaveDetailData.leaveDetail?.categoryType ?? "", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                            TextEditField(label: "Reason", briefReasonPlaceholder: adminLeaveViewModel.adminLeaveDetailResponse?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 170)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        // Hide approve/reject buttons when status is approved or rejected
                        if adminLeaveViewModel.adminLeaveDetailResponse?.statusType != .approved && adminLeaveViewModel.adminLeaveDetailResponse?.statusType != .rejected {
                            HStack{
                                CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                    let responseDialog = AdminPermissionRequest(responseDialog: "Just accept it")
                                    adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .rejected, responseDialog: responseDialog)
                                    dismiss()
                                }
                                CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                    let responseDialog = AdminPermissionRequest(responseDialog: "")
                                    adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .approved, responseDialog: responseDialog)
                                    dismiss()
                                }
                            }
                        }
//                        HStack{
//                            CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
//                                let responseDialog = AdminPermissionRequest(responseDialog: "Just accept it")
//                                adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .rejected, responseDialog: responseDialog)
//                                dismiss()
//                            }
//                            CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
//                                let responseDialog = AdminPermissionRequest(responseDialog: "")
//                                adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .approved, responseDialog: responseDialog)
//                                dismiss()
//                            }
//                        }
                        Spacer()
                    }
                    .padding()
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbarBackground(.clear, for: .navigationBar)
                .shadow(radius: 0.2)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.backward")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.black)
                                .padding(8)
                                .background(Color.clear)
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Leave Details")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                    
                }
            }
            .onAppear{
                adminLeaveViewModel.getRequestLeaveByID(leaveID: leaveId)
            }
        }
    }
}

#Preview {
    NavigationView{
        LeaveDetailView(role: UserRoles.admin, adminLeaveViewModel: AdminLeaveRequestViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
