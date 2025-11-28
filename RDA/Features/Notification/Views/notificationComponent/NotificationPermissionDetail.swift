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
        switch permissionViewModel.category {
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
    var permissionId: String = ""
    @ObservedObject var permissionViewModel: PermissionViewModel
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(
                            geometry: geometry,
                            fullname: permissionViewModel.permissionDetail?.appUser?.fullName ?? "",
                            studentClass: permissionViewModel.permissionDetail?.appUser?.className ?? "PVH",
                            status: permissionViewModel.permissionDetail?.status ?? .pending, imageUrl: permissionViewModel.permissionDetail?.appUser?.userInfo.imageURL ?? "")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Request Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                                .bold()
                            HStack{
                                DateView(label: "Date", selectedDate: permissionViewModel.permissionDetail?.requestDate ?? " ", iconUrl: "calendar")
                                DateView(label: "Time", selectedDate: permissionViewModel.permissionDetail?.requestTime.toAMPM() ?? "", iconUrl: "clock.arrow.circlepath")
                            }
                            HStack{
                                DurationLabel(duration: permissionViewModel.permissionDetail?.categoryType.toReadableTitle() ?? " ", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                            }
                            HStack{
                                FieldView(labelName: "Shift", text: (permissionViewModel.permissionDetail?.shift ?? .defaultValue).rawValue)
                            }
                            
                            TextEditField(label: reasonType, briefReasonPlaceholder: permissionViewModel.permissionDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true)
                        }
                        .padding()
                        .padding(.top, 20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        Spacer()
                    }
                    .padding()
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbarBackground(.clear, for: .navigationBar)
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
                        Text("Permission Detail")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                }
            }
            .onAppear{
                permissionViewModel.getRequestPermissionByID(perimissionID: permissionId)
            }
        }
    }
}

#Preview {
    NavigationStack{
        NotificationPermissionDetail(role: UserRoles.admin, permissionViewModel: PermissionViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
