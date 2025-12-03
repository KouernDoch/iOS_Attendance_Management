//
//  NotificationOvertimeDetail.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//
import SwiftUI

struct NotificationOvertimeDetail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var role: UserRoles
    var notificationRelateId: String = ""
    @StateObject var viewModel = NotificationOvertimeDetailViewModel()
    @StateObject var alertManager = NativeAlertManager.shared
    var senderId: String
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                    if viewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                        switch role {
                        case .staff:
                            // Show staff view if staff data exists, otherwise show student view
                            if viewModel.staffOvertimeDetail != nil {
                                staffOvertimeView(geometry: geometry)
                            } else if viewModel.studentOvertimeDetail != nil {
                                studentOvertimeView(geometry: geometry)
                            } else if let error = viewModel.errorMessage {
                                VStack {
                                    Text("Error loading overtime")
                                        .foregroundStyle(.error)
                                    Text(error)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding()
                            }
                        case .student:
                            // Show staff view if staff data exists (student viewing staff overtime), otherwise show student view
                            if viewModel.staffOvertimeDetail != nil {
                                staffOvertimeView(geometry: geometry)
                            } else if viewModel.studentOvertimeDetail != nil {
                                studentOvertimeView(geometry: geometry)
                            } else if let error = viewModel.errorMessage {
                                VStack {
                                    Text("Error loading overtime")
                                        .foregroundStyle(.error)
                                    Text(error)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding()
                            }
                        case .admin:
                            // Show staff view if staff data exists, otherwise show student view
                            if viewModel.staffOvertimeDetail != nil {
                                adminOvertimeView(geometry: geometry)
                            } else if viewModel.studentOvertimeDetail != nil {
                                studentOvertimeView(geometry: geometry)
                            } else if let error = viewModel.errorMessage {
                                VStack {
                                    Text("Error loading overtime")
                                        .foregroundStyle(.error)
                                    Text(error)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding()
                            }
                        }
                    }
                }
                .padding()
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
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Overtime Detail")
                            .bold()
                }
            }
            .task(id: "\(notificationRelateId)-\(role)") {
                guard !notificationRelateId.isEmpty else { return }
                if role == .admin {
                    await viewModel.getAdminOvertimeNotificationDetail(notificationID: notificationRelateId)
                } else if role == .staff {
                    await viewModel.getStaffOvertimeNotificationDetail(notificationID: notificationRelateId)
                } else if role == .student {
                    // For students, try both the notificationID and as a potential standby instructor ID
                    // This allows fetching rejection reasons from the standby instructor endpoint
                    await viewModel.getStudentOvertimeNotificationDetail(
                        notificationID: notificationRelateId,
                        standbyInstructorId: notificationRelateId,
                        studentUserId: senderId
                    )
                }
            }
        }
    }
    
    // staff overtime viiew
    @ViewBuilder
    private func staffOvertimeView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 18) {
            // Show all instructors
            if let instructors = viewModel.staffOvertimeDetail?.instructor, !instructors.isEmpty {
                VStack(spacing: 12) {
                    ForEach(Array(instructors.enumerated()), id: \.offset) { index, instructor in
                        if senderId == instructor.userID {
                            CustomToolBarProfile(
                                geometry: geometry,
                                fullname: instructor.fullName,
                                studentClass: instructor.className ?? "Unknown",
                                status: viewModel.staffOvertimeDetail?.status ?? .pending,
                                imageUrl: instructor.userInfo.imageURL ?? ""
                            )
                        }
                    }
                    
//                    ForEach(Array(instructors.enumerated()), id: \.offset) { index, instructor in
//                        CustomToolBarProfile(
//                            geometry: geometry,
//                            fullname: instructor.fullName,
//                            studentClass: instructor.className ?? "PVH",
//                            status: viewModel.staffOvertimeDetail?.status ?? .pending,
//                            imageUrl: instructor.userInfo.imageURL ?? ""
//                        )
//                        if index < instructors.count - 1 {
//                            Divider()
//                        }
//                    }
                }
            }
            Divider()
            VStack(alignment: .leading, spacing: 20) {
                Text(languageManager.localizedString(forKey: "Overtime Information"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .foregroundStyle(.prime)
                    .fontWeight(.semibold)
                
//                HStack {
//                    if let instructors = viewModel.staffOvertimeDetail?.instructor, !instructors.isEmpty {
//                        MarqeeLabel(
//                            label: "Stand By Instructor",
//                            text: instructors.map { $0.fullName }.joined(separator: ", ")
//                        )
//                    }
//                    DateView(
//                        label: "Date",
//                        selectedDate: viewModel.staffOvertimeDetail?.dutyDate.formattedDate() ?? ""
//                    )
//                }
                
                HStack {
                    DateView(
                        label: "Start Time",
                        selectedDate: viewModel.staffOvertimeDetail?.startTime ?? "",
                        iconUrl: "clock.arrow.circlepath"
                    )
                    DateView(
                        label: "End Time",
                        selectedDate: viewModel.staffOvertimeDetail?.endTime ?? "",
                        iconUrl: "clock.arrow.circlepath"
                    )
                }
                
                HStack {
                    DurationLabel(
                        duration: viewModel.staffOvertimeDetail?.duration ?? "--:--",
                        isViewOnly: true
                    )
                    DateView(
                        label: "Date",
                        selectedDate: viewModel.staffOvertimeDetail?.dutyDate
                            .formattedDate() ?? ""
                    )
//                    DurationLabel(
//                        duration: (viewModel.staffOvertimeDetail?.isWeekday ?? false) ? "Week Day" : "Weekend",
//                        isViewOnly: true,
//                        labelName: "Type",
//                        iconUrl: "circle.grid.2x2"
//                    )
                }
                
                TextEditField(
                    label: "Objective",
                    briefReasonPlaceholder: viewModel.staffOvertimeDetail?.objective ?? "",
                    briefReason: .constant(""),
                    isViewOnly: true
                )
                
                // Admin reject reason for staff overtime (when rejected and response exists)
                if viewModel.staffOvertimeDetail?.status == .rejected,
                   let adminReason = viewModel.staffOvertimeDetail?.adminResponseDTO?.responseDialog,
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
        }
    }
    
    // for student overtime view
    @ViewBuilder
    private func studentOvertimeView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 18) {
            CustomToolBarProfile(
                geometry: geometry,
                fullname: viewModel.studentOvertimeDetail?.currentUser?.fullName ?? "Unknown User",
                studentClass: viewModel.studentOvertimeDetail?.className ?? "Unknown Class",
                status: viewModel.studentOvertimeDetail?.status ?? .pending,
                imageUrl: viewModel.studentOvertimeDetail?.currentUser?.userInfo.imageURL ?? ""
            )
            Divider()
            VStack(alignment: .leading, spacing: 20) {
                Text(languageManager.localizedString(forKey: "Overtime Information"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .foregroundStyle(.prime)
                    .fontWeight(.semibold)
                
                HStack {
                    DateView(
                        label: "Start Time",
                        selectedDate: viewModel.studentOvertimeDetail?.startedTime ?? "--:--:--",
                        iconUrl: "clock.arrow.circlepath"
                    )
                    DateView(
                        label: "End Time",
                        selectedDate: viewModel.studentOvertimeDetail?.endedTime ?? "--:--:--",
                        iconUrl: "clock.arrow.circlepath"
                    )
                }
                
                HStack {
                    DurationLabel(
                        duration: viewModel.studentOvertimeDetail?.duration.formattedDuration() ?? "--:--:--",
                        isViewOnly: true
                    )
                    DateView(
                        label: "Date",
                        selectedDate: viewModel.studentOvertimeDetail?.requestTime.formattedDate() ?? "--:--:--",
                        iconUrl: "calendar"
                    )
                }
                
                TextEditField(
                    label: "Objective",
                    briefReasonPlaceholder: viewModel.studentOvertimeDetail?.objective ?? "",
                    briefReason: .constant(""),
                    isViewOnly: true
                )
                
                // Admin reject reason for student overtime (when rejected and response exists)
                if viewModel.studentOvertimeDetail?.status == .rejected,
                   let adminReason = viewModel.studentOvertimeDetail?.adminResponseDTO?.responseDialog,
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
            .padding(.vertical, 10)
            .background(.whi)
            .cornerRadius(15)
        }
    }
    
    
    // for admin overtime view
    @ViewBuilder
    private func adminOvertimeView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 18) {
            // Show all instructors
            if let instructors = viewModel.staffOvertimeDetail?.instructor, !instructors.isEmpty {
                VStack(spacing: 12) {
                    ForEach(Array(instructors.enumerated()), id: \.offset) { index, instructor in
                        CustomToolBarProfile(
                            geometry: geometry,
                            fullname: instructor.fullName,
                            studentClass: instructor.className ?? "PVH",
                            status: viewModel.staffOvertimeDetail?.status ?? .pending,
                            imageUrl: instructor.userInfo.imageURL ?? ""
                        )
                        if index < instructors.count - 1 {
                            Divider()
                        }
                    }
                }
            }
            Divider()
            VStack(alignment: .leading, spacing: 20) {
                Text(languageManager.localizedString(forKey: "Overtime Information"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .foregroundStyle(.prime)
                    .bold()
                
                HStack {
                    if let instructors = viewModel.staffOvertimeDetail?.instructor, !instructors.isEmpty {
                        MarqeeLabel(
                            label: "Stand By Instructor",
                            text: instructors.map { $0.fullName }.joined(separator: ", ")
                        )
                    }
                    DateView(
                        label: "Date",
                        selectedDate: viewModel.staffOvertimeDetail?.dutyDate.formattedDate() ?? ""
                    )
                }
                
                HStack {
                    DateView(
                        label: "Start At",
                        selectedDate: viewModel.staffOvertimeDetail?.startTime ?? "",
                        iconUrl: "clock.arrow.circlepath"
                    )
                    DateView(
                        label: "End At",
                        selectedDate: viewModel.staffOvertimeDetail?.endTime ?? "",
                        iconUrl: "clock.arrow.circlepath"
                    )
                }
                
                HStack {
                    DurationLabel(
                        duration: viewModel.staffOvertimeDetail?.duration ?? "--:--",
                        isViewOnly: true
                    )
                    DurationLabel(
                        duration: (viewModel.staffOvertimeDetail?.isWeekday ?? false) ? "Week Day" : "Weekend",
                        isViewOnly: true,
                        labelName: "Type",
                        iconUrl: "circle.grid.2x2"
                    )
                }
                
                TextEditField(
                    label: "Objective",
                    briefReasonPlaceholder: viewModel.staffOvertimeDetail?.objective ?? "",
                    briefReason: .constant(""),
                    isViewOnly: true
                )
                
                // Admin reject reason for admin overtime view (when rejected and response exists)
                if viewModel.staffOvertimeDetail?.status == .rejected,
                   let adminReason = viewModel.staffOvertimeDetail?.adminResponseDTO?.responseDialog,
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
        }
    }
    
    private func calculateDuration(start: String, end: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let startDate = formatter.date(from: start),
              let endDate = formatter.date(from: end) else {
            return "--:--"
        }
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: startDate, to: endDate)
        
        if let hours = components.hour, let minutes = components.minute {
            return String(format: "%02d:%02d", hours, minutes)
        }
        
        return "--:--"
    }
}

#Preview {
    NavigationStack {
        ZStack {
            Color.background.ignoresSafeArea()
            NotificationOvertimeDetail(
                role: .student,
                notificationRelateId: "",
                senderId: ""
            )
                .environmentObject(LanguageManager.shared)
        }
    }
}
