//
//  PermissionDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI


struct PermissionDetailView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var requestDetailType = "permission_request"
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
    var permissionId: String = ""
    @ObservedObject var adminPermissionViewModel: AdminPermissionViewModel
    @StateObject private var alert = NativeAlertManager.shared
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    if adminPermissionViewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                        VStack(spacing: 18) {
                            CustomToolBarProfile(geometry: geometry, fullname: adminPermissionViewModel.adminPermissionDetailResponse?.appUser.fullName ?? "", studentClass: adminPermissionViewModel.adminPermissionDetailResponse?.appUser.className ?? "PVH", status: adminPermissionViewModel.adminPermissionDetailResponse?.status ?? .pending, imageUrl: adminPermissionViewModel.adminPermissionDetailResponse?.appUser.userInfo.imageURL ?? "https://i.pinimg.com/736x/75/29/93/7529939a5645116bfbd9044ed049ff37.jpg")
                        Divider()
                            .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.4))
                            .frame(height: 1)

                        VStack(alignment:.leading, spacing: 20){
                            HStack{
                                Text(languageManager.localizedString(forKey: requestDetailType))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .foregroundStyle(.prime)
                                Spacer()
                            }
                            Divider()
                                .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.4))
                                .frame(height: 1)
                            
                            HStack{
                                DateView(label: "Date", selectedDate: adminPermissionViewModel.adminPermissionDetailResponse?.requestDate ?? "", iconUrl: "calendar")
//                                DurationLabel(duration: adminPermissionViewModel.adminPermissionDetailResponse?.requestTime ?? "" , isViewOnly: true)
                                DateView(label: languageManager.localizedString(forKey: "time"), selectedDate: adminPermissionViewModel.adminPermissionDetailResponse?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                            }
                            HStack{
                                DurationLabel(duration: adminPermissionViewModel.adminPermissionDetailResponse?.categoryType ?? "", isViewOnly: true, labelName: languageManager.localizedString(forKey: "request_type"), iconUrl: "circle.grid.2x2")
                            }
                            FieldView(labelName: "Shift", text: adminPermissionViewModel.adminPermissionDetailResponse?.shift ?? "")
                            
                            TextEditField(label: languageManager.localizedString(forKey: "reason"), briefReasonPlaceholder: adminPermissionViewModel.adminPermissionDetailResponse?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 170)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        // Hide approve/reject buttons when status is approved or rejected
                        if adminPermissionViewModel.adminPermissionDetailResponse?.status != .approved && adminPermissionViewModel.adminPermissionDetailResponse?.status != .rejected {
                            HStack{
                                CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                              let rootViewController = windowScene.windows.first?.rootViewController else {
                                            return
                                        }
                                        
                                        let alertController = UIAlertController(
                                            title: languageManager.localizedString(forKey: "reject_permission_request"),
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
                                            adminPermissionViewModel.updateStatus(permissionId: permissionId, statusType: .rejected, responseDialog: responseDialog)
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
                                    adminPermissionViewModel.updateStatus(permissionId: permissionId, statusType: .approved, responseDialog: responseDialog)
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
                        Text(languageManager.localizedString(forKey: "permission_detail"))
                            .bold()
                    }
                }
            }
            .onAppear{
                adminPermissionViewModel.getRequestPermissionByID(perimissionID: permissionId)
            }
        }
    }
}

//#Preview {
//    NavigationView{
//        PermissionDetailView(role: UserRoles.admin, mockPermissionDetailData:  MockDataViewModel())
//            .environmentObject(LanguageManager.shared)
//    }
//}
