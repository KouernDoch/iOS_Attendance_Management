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
    
    var requestDetailType = "leave_request1"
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
    @StateObject private var alert = NativeAlertManager.shared
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    if adminLeaveViewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                        VStack(spacing: 18) {
                            let studentClass =
                            adminLeaveViewModel.adminLeaveDetailResponse?.appUser.userInfo.role?.capitalized == "Student"
                                ? (adminLeaveViewModel.adminLeaveDetailResponse?.appUser.className ?? "PVH")
                            : (adminLeaveViewModel.adminLeaveDetailResponse?.appUser.className ?? "IT Instructor")

                            CustomToolBarProfile(geometry: geometry, fullname: adminLeaveViewModel.adminLeaveDetailResponse?.appUser.fullName ?? "NANI", studentClass: studentClass, status: adminLeaveViewModel.adminLeaveDetailResponse?.statusType ?? .pending, imageUrl : adminLeaveViewModel.adminLeaveDetailResponse?.appUser.userInfo.imageURL ?? "https://i.pinimg.com/736x/75/29/93/7529939a5645116bfbd9044ed049ff37.jpg")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            HStack{
                                Text(languageManager.localizedString(forKey: requestDetailType))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .foregroundStyle(.prime)
                                Spacer()
                            }
                            Divider()
                            
                            HStack{
                                DateView(label: "start_date", selectedDate: adminLeaveViewModel.adminLeaveDetailResponse?.startedDate ?? "", iconUrl: "calendar")
                                DateView(label: "end_date", selectedDate: adminLeaveViewModel.adminLeaveDetailResponse?.endedDate ?? "", iconUrl: "calendar")
                                
                            }
                            HStack{
                                DurationLabel(duration: durationText, isViewOnly: true)
                                FieldView(labelName: "Shift", text:adminLeaveViewModel.adminLeaveDetailResponse?.shiftType ?? "")
                            }
                            TextEditField(label: languageManager.localizedString(forKey: "reason"), briefReasonPlaceholder: adminLeaveViewModel.adminLeaveDetailResponse?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 170)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        // Hide approve/reject buttons when status is approved or rejected
                        if adminLeaveViewModel.adminLeaveDetailResponse?.statusType != .approved && adminLeaveViewModel.adminLeaveDetailResponse?.statusType != .rejected {
                            HStack{
                                CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                              let rootViewController = windowScene.windows.first?.rootViewController else {
                                            return
                                        }
                                        
                                        let alertController = UIAlertController(
                                            title: languageManager.localizedString(forKey: "reject_leave_request"),
                                            message: languageManager.localizedString(forKey: "please_provide_reason_for_rejection"),
                                            preferredStyle: .alert
                                        )
                                        
                                        alertController.addTextField { textField in
                                            textField.placeholder = languageManager.localizedString(forKey: "enter_reason")
                                            textField.autocapitalizationType = .sentences
                                            textField.autocorrectionType = .yes
                                        }
                                        
                                       
                                        let confirmAction = UIAlertAction(
                                            title: languageManager.localizedString(forKey: "Reject"),
                                            style: .destructive
                                        ) { _ in
                                            guard let reasonText = alertController.textFields?.first?.text, !reasonText.isEmpty else {
                                                print("Reason cannot be empty")
                                                return
                                            }
                                            
                                            // Perform rejection with reason
                                            let responseDialog = AdminPermissionRequest(responseDialog: reasonText)
                                            adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .rejected, responseDialog: responseDialog)
                                            dismiss()
                                        }
                                        
                                        
                                        let cancelAction = UIAlertAction(
                                            title: languageManager.localizedString(forKey: "cancel"),
                                            style: .cancel
                                        )
                                        
                                        alertController.addAction(cancelAction)
                                        alertController.addAction(confirmAction)
                                        
                                        rootViewController.present(alertController, animated: true)
                                    }
                                }
                                CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                    let responseDialog = AdminPermissionRequest(responseDialog: "")
                                    adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .approved, responseDialog: responseDialog)
                                    dismiss()
                                }
                            }
                        }

                        Spacer()
                    }
                    .padding()
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .shadow(radius: 0.2)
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
                    ToolbarItem(placement: .principal){
                        Text(languageManager.localizedString(forKey: "leave_detail"))
                            .bold()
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
