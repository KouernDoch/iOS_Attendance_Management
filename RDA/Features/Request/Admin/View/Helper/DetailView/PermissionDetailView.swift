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
    @ObservedObject var mockPermissionDetailData: MockDataViewModel
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: mockPermissionDetailData.permissionDetail?.appUser.fullName ?? "", studentClass: mockPermissionDetailData.permissionDetail?.appUser.userInfo.university ?? "", status: mockPermissionDetailData.permissionDetail?.status ?? .pending, imageUrl: "student2")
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
                                DateView(label: "Date", selectedDate: mockPermissionDetailData.permissionDetail?.requestDate ?? "", iconUrl: "calendar")
                                DurationLabel(duration: mockPermissionDetailData.permissionDetail?.requestTime ?? "" , isViewOnly: true)
                            }
                            HStack{
                                DurationLabel(duration: mockPermissionDetailData.permissionDetail?.categoryType ?? "", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                                DateView(label: "Time", selectedDate: mockPermissionDetailData.permissionDetail?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                            }
                            TextEditField(label: "Reason", briefReasonPlaceholder: mockPermissionDetailData.permissionDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 170)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        HStack{
                            CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                mockPermissionDetailData.rejectPermission(id: permissionId)
                                dismiss()
                            }
                            CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                mockPermissionDetailData.approvePermission(id: permissionId)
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
                mockPermissionDetailData.getPermissionById(permissionId)
            }
        }
    }
}

#Preview {
    NavigationView{
        PermissionDetailView(role: UserRoles.admin, mockPermissionDetailData:  MockDataViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
