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
    
    var requestDetailType = "Permission Request"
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
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: adminPermissionViewModel.adminPermissionDetailResponse?.appUser.fullName ?? "", studentClass: adminPermissionViewModel.adminPermissionDetailResponse?.appUser.userInfo.university ?? "", status: adminPermissionViewModel.adminPermissionDetailResponse?.status ?? .pending, imageUrl: adminPermissionViewModel.adminPermissionDetailResponse?.appUser.userInfo.imageURL ?? "")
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
                                DateView(label: "Date", selectedDate: adminPermissionViewModel.adminPermissionDetailResponse?.requestDate ?? "", iconUrl: "calendar")
//                                DurationLabel(duration: adminPermissionViewModel.adminPermissionDetailResponse?.requestTime ?? "" , isViewOnly: true)
                                DateView(label: "Time", selectedDate: adminPermissionViewModel.adminPermissionDetailResponse?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                            }
                            HStack{
                                DurationLabel(duration: adminPermissionViewModel.adminPermissionDetailResponse?.categoryType ?? "", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
//                                DateView(label: "Time", selectedDate: adminPermissionViewModel.adminPermissionDetailResponse?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                                FieldView(labelName: "Shift", text: adminPermissionViewModel.adminPermissionDetailResponse?.shift ?? "")
                            }
                            TextEditField(label: "Reason", briefReasonPlaceholder: adminPermissionViewModel.adminPermissionDetailResponse?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 170)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        HStack{
                            CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                let responseDialog = AdminPermissionRequest(responseDialog: "Just accept it")
                                adminPermissionViewModel.updateStatus(permissionId: permissionId, statusType: .rejected, responseDialog: responseDialog)
                                dismiss()
                            }
                            CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: permissionId, statusType: .approved, responseDialog: responseDialog)
                                dismiss()
                            }
                        }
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
                        Text("Permission Details")
                            .font(.headline)
                            .foregroundStyle(.black)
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
