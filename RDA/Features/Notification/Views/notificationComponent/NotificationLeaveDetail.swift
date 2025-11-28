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
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Reason For Leave"
    var role: UserRoles
    var status: Status = .pending
    
    @ObservedObject var leaveViewModel: LeaveRequestViewModel
    @StateObject private var alert = NativeAlertManager.shared
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(
                            geometry: geometry,
                            fullname: leaveViewModel.leaveRequestDetailResponse?.appUser?.fullName ?? "",
                            studentClass: leaveViewModel.leaveRequestDetailResponse?.appUser?.className ?? "PVH",
                            status: leaveViewModel.leaveRequestDetailResponse?.statusType ?? .pending,
                            imageUrl: leaveViewModel.leaveRequestDetailResponse?.appUser?.userInfo.imageURL ?? ""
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
                            // duration label
                            DurationLabel(
                                duration: "Leave Early",
                                isViewOnly: true,
                                labelName: "Request Type",
                                iconUrl: "circle.grid.2x2"
                            )
                            HStack{
                                DateView(
                                    label: "Start Date",
                                    selectedDate: leaveViewModel.leaveRequestDetailResponse?.startedDate ?? ""
                                )
                                DateView(
                                    label: "End Date",
                                    selectedDate: leaveViewModel.leaveRequestDetailResponse?.endedDate ?? ""
                                )
                            }
                            
                            // duration and shift
                            HStack{
                                DurationLabel(
                                    duration: "2.5 hours",
                                    isViewOnly: true
                                )

                                FieldView(
                                    labelName: "Shift",
                                    text: "Morning"
                                )
                            }
                
                            HStack{
                                TextEditField(
                                    label: reasonType,
                                    briefReasonPlaceholder: "reason for request",
                                    briefReason: .constant(""),
                                    isViewOnly: true,
                                    height: 180
                                )
                            }
                        }
                        .padding()
                        .padding(.top,20)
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
                        Text("Leave Detail")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                }
            }
        }
//        .onAppear{
//            leaveViewModel.getLeaveRequestById(leaveId: leaveId)
//        }
           
    }
        
}

#Preview {
    NavigationStack{
        NotificationLeaveDetail(
            role: UserRoles.staff,
            leaveViewModel: LeaveRequestViewModel()
        )
        .environmentObject(LanguageManager.shared)
    }
}
