//
//  OvertimeDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 11/3/25.
//

//
//  OvertimeDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

struct OvertimeDetailView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme
   
    
    var requestDetailType = "Overtime Information"
    var reasonType: String = "Brief Reason"
    var role: UserRoles
    var status : Status = .pending
    
    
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
    var overtimeId: String
    @ObservedObject var adminOvertimeViewModel: AdminOvertimeViewModel
    @StateObject private var alert = NativeAlertManager.shared
    var body: some View {
        GeometryReader { geometry in
            ZStack{
                Color(colorScheme == .light ? Color.background : Color.clear)
                    .ignoresSafeArea(.all)
                ScrollView(.vertical, showsIndicators: false){
                    VStack(spacing: 20) {
                        if adminOvertimeViewModel.isLoading || adminOvertimeViewModel.overtimeDetailResponse == nil {
                            NotificationDetailSkeletonView(geometry: geometry)
                        } else {
                        VStack(spacing: 18) {
                            VStack(alignment:.leading, spacing: 20){
                                HStack{
                                    Text(languageManager.localizedString(forKey: requestDetailType))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.prime)
                                    Spacer()
                                    Button(action: {
                                        
                                    }) {
                                        let statusText = (adminOvertimeViewModel.overtimeDetailResponse?.status ?? .pending).rawValue

                                        Text(languageManager.localizedString(forKey: statusText))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                                            .foregroundStyle(color)
                                            .bold()
                                            .padding(5)
                                            .padding(.horizontal, 3)
                                            .overlay {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(color.opacity(0.1))
                                                    .stroke(Color(color), lineWidth: 1)
                                            }
                                    }

                                }
                                Divider()
                                HStack{
                                    MarqeeLabel(label: "Stand By Instructor", text: adminOvertimeViewModel.overtimeDetailResponse?.instructor.map { $0.fullName }.joined(separator: ", ") ?? "No Instructor")
                                    DateView(label: "Date", selectedDate: adminOvertimeViewModel.overtimeDetailResponse?.dutyDate.formattedDate() ?? "")
                                }
                                HStack{
                                    DateView(label: "start_at", selectedDate: adminOvertimeViewModel.overtimeDetailResponse?.startTime ?? "", iconUrl: "clock.arrow.circlepath")
                                    DateView(label: "end_at", selectedDate: adminOvertimeViewModel.overtimeDetailResponse?.endTime ?? "", iconUrl: "clock.arrow.circlepath")
                                }
                                HStack{
                                    DurationLabel(
                                        duration: calculateDuration(start: adminOvertimeViewModel.overtimeDetailResponse?.startTime ?? "10:00",
                                                                    end: adminOvertimeViewModel.overtimeDetailResponse?.endTime ?? "12:00"),
                                                  isViewOnly: true)
                                    DurationLabel(
                                        duration: (adminOvertimeViewModel.overtimeDetailResponse?.isWeekday ?? false)
                                            ? "Week Day"
                                            : "Weekend",
                                        isViewOnly: true,
                                        labelName: "type",
                                        iconUrl: "circle.grid.2x2"
                                    )

                                }
                            }
                            .padding()
                            .padding(.top, 20)
                            .background(.whi)
                            .cornerRadius(15)
                            
                            VStack(alignment:.leading, spacing: 20){
                                HStack{
                                    Text("Member")
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.prime)
                                    Spacer()
                                    HStack{
                                        Image(systemName: "person.2")
                                            .resizable()
                                            .frame(width: 18, height: 18)
                                        Text(languageManager.localizedString(forKey: "\(adminOvertimeViewModel.overtimeDetailResponse?.totalStudentOvertimes ?? 10) Attendaces"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                            .bold()
                                    }
                                }
                                Divider()
                                ScrollView(.vertical, showsIndicators: false) {
                                    LazyVGrid(
                                        columns: [GridItem(.flexible())],
                                        spacing: 16
                                    ) {
                                        ForEach(adminOvertimeViewModel.overtimeDetailResponse?.studentsWithOvertime ?? [], id: \.overtimeID) { item in
                                            CustomOvertimeRequestCard(
                                                name: item.currentUser.fullName,
                                                decs: item.objective,
                                                imageProfile: item.currentUser.userInfo.imageURL ?? "",
                                                time: item.duration.formattedOnlyHourly(),
                                                date: item.requestTime.formattedDate()
                                            )
                                        }

                                    }
                                }
                                .frame(height: 450)
                            }
                            .padding()
                            .padding(.top, 5)
                            .background(.whi)
                            .cornerRadius(15)
                            
                            // Hide approve/reject buttons when status is approved or rejected
                            if adminOvertimeViewModel.overtimeDetailResponse?.status != .approved && adminOvertimeViewModel.overtimeDetailResponse?.status != .rejected {
                                HStack{
                                    CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                        
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                                  let rootViewController = windowScene.windows.first?.rootViewController else {
                                                return
                                            }
                                            
                                            let alertController = UIAlertController(
                                                title: languageManager.localizedString(forKey: "reject_overtime_request"),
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
                                                if adminOvertimeViewModel.overtimeDetailResponse?.isApproved == true {
                                                    adminOvertimeViewModel.updateOvertimeStatus(overtimeID: overtimeId, status: .rejected, responseDialog: responseDialog)
                                                } else {
                                                    adminOvertimeViewModel.updateStaffOvertimeStatus(overtimeID: overtimeId, status: .rejected, responseDialog: responseDialog)
                                                }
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
                                    VStack{
                                        CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                            let responseDialog = AdminPermissionRequest(responseDialog: "")
                                            if adminOvertimeViewModel.overtimeDetailResponse?.isApproved == true {
                                                adminOvertimeViewModel.updateOvertimeStatus(overtimeID: overtimeId, status: .approved, responseDialog: responseDialog)
                                            } else {
                                                adminOvertimeViewModel.updateStaffOvertimeStatus(overtimeID: overtimeId, status: .approved, responseDialog: responseDialog)
                                            }
                                            dismiss()
                                        }
                                    }
                                    
                                }
                            }

                            Spacer()
                        }
                        .padding()
                        }
                    }
                }
            }
            .onAppear {
                adminOvertimeViewModel.getOvertimeByID(overtimeID: overtimeId)
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarTitleDisplayMode(.inline)
            .shadow(radius: 0.2)
            .toolbar{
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
                    Text(languageManager.localizedString(forKey: "overtime_detail"))
                        .bold()
                }
            }
        }
        
    }
    
    private func calculateDuration(start: String, end: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let startDate = formatter.date(from: start),
              let endDate = formatter.date(from: end) else {
            return "Invalid time"
        }
        
        let diff = Calendar.current.dateComponents([.hour, .minute], from: startDate, to: endDate)
        let hours = diff.hour ?? 0
        let minutes = diff.minute ?? 0
        
        if hours == 0 {
            return "\(minutes)m"
        } else if minutes == 0 {
            return "\(hours)h"
        } else {
            return "\(hours)h \(minutes)m"
        }
    }
}

#Preview {
    NavigationView{
        OvertimeDetailView(role: UserRoles.admin,overtimeId: "1223333", adminOvertimeViewModel: AdminOvertimeViewModel())
            .environmentObject(LanguageManager.shared)
    }
}

