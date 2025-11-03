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
    var permissionId: String = ""
    @ObservedObject var mockLeaveDetailData: MockDataViewModel
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: mockLeaveDetailData.leaveDetail?.appUser.fullName ?? "", studentClass: mockLeaveDetailData.leaveDetail?.appUser.userInfo.university ?? "", status: mockLeaveDetailData.leaveDetail?.status ?? .pending, imageUrl: "student1")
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
                                DateView(label: "Date", selectedDate: mockLeaveDetailData.leaveDetail?.requestDate ?? "", iconUrl: "calendar")
                                DateView(label: "Time", selectedDate: mockLeaveDetailData.leaveDetail?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                                
                            }
                            HStack{
                                DurationLabel(duration: "2 hours", isViewOnly: true)
                                FieldView(labelName: "Shift", text: mockLeaveDetailData.leaveDetail?.shift ?? "")
                            }
                            DurationLabel(duration: mockLeaveDetailData.leaveDetail?.categoryType ?? "", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                            TextEditField(label: "Reason", briefReasonPlaceholder: mockLeaveDetailData.leaveDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 170)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        HStack{
                            CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                mockLeaveDetailData.rejectLeave(id: permissionId)
                                dismiss()
                            }
                            CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                mockLeaveDetailData.approveLeave(id: permissionId)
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
                        Text("Leave Details")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                    
                }
            }
            .onAppear{
                mockLeaveDetailData.getLeaveById(permissionId)
            }
        }
    }
}

#Preview {
    NavigationView{
        LeaveDetailView(role: UserRoles.admin, mockLeaveDetailData:  MockDataViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
