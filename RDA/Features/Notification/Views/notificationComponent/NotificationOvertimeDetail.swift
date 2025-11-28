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
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else {
                        switch role {
                        case .staff:
                            staffOvertimeView(geometry: geometry)
                        case .student:
                            studentOvertimeView(geometry: geometry)
                        case .admin:
                            adminOvertimeView(geometry: geometry)
                        }
                    }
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
                        Text("Overtime Detail")
                            .font(.headline)
                            .foregroundStyle(.black)
                }
            }
            .task {
                switch role {
                case .staff:
                    await viewModel.getStaffOvertimeNotificationDetail(notificationID: notificationRelateId)
                case .student:
                    await viewModel.getStudentOvertimeNotificationDetail(notificationID: notificationRelateId)
                case .admin:
                    await viewModel.getAdminOvertimeNotificationDetail(notificationID: notificationRelateId)
                }
            }
        }
    }
    
    // staff overtime viiew
    @ViewBuilder
    private func staffOvertimeView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 18) {
            if let firstInstructor = viewModel.staffOvertimeDetail?.instructor?.first {
                CustomToolBarProfile(
                    geometry: geometry,
                    fullname: firstInstructor.fullName,
                    studentClass: firstInstructor.className ?? "PVH",
                    status: viewModel.staffOvertimeDetail?.status ?? .pending,
                    imageUrl: firstInstructor.userInfo.imageURL ?? ""
                )
            }
            Divider()
            VStack(alignment: .leading, spacing: 20) {
                Text(languageManager.localizedString(forKey: "Overtime Information"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .foregroundStyle(.prime)
                    .fontWeight(.semibold)
                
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
            if let firstInstructor = viewModel.adminOvertimeDetail?.instructor.first {
                CustomToolBarProfile(
                    geometry: geometry,
                    fullname: firstInstructor.fullName,
                    studentClass: firstInstructor.className ?? "PVH",
                    status: viewModel.adminOvertimeDetail?.status ?? .pending,
                    imageUrl: firstInstructor.userInfo.imageURL
                )
            }
            Divider()
            VStack(alignment: .leading, spacing: 20) {
                Text(languageManager.localizedString(forKey: "Overtime Information"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .foregroundStyle(.prime)
                    .bold()
                
                HStack {
                    if let instructors = viewModel.adminOvertimeDetail?.instructor, !instructors.isEmpty {
                        MarqeeLabel(
                            label: "Stand By Instructor",
                            text: instructors.map { $0.fullName }.joined(separator: ", ")
                        )
                    }
                    DateView(
                        label: "Date",
                        selectedDate: viewModel.adminOvertimeDetail?.dutyDate.formattedDate() ?? ""
                    )
                }
                
                HStack {
                    DateView(
                        label: "Start At",
                        selectedDate: viewModel.adminOvertimeDetail?.startTime ?? "",
                        iconUrl: "clock.arrow.circlepath"
                    )
                    DateView(
                        label: "End At",
                        selectedDate: viewModel.adminOvertimeDetail?.endTime ?? "",
                        iconUrl: "clock.arrow.circlepath"
                    )
                }
                
                HStack {
                    DurationLabel(
                        duration: calculateDuration(
                            start: viewModel.adminOvertimeDetail?.startTime ?? "10:00",
                            end: viewModel.adminOvertimeDetail?.endTime ?? "12:00"
                        ),
                        isViewOnly: true
                    )
                    DurationLabel(
                        duration: (viewModel.adminOvertimeDetail?.isWeekday ?? false) ? "Week Day" : "Weekend",
                        isViewOnly: true,
                        labelName: "Type",
                        iconUrl: "circle.grid.2x2"
                    )
                }
                
                TextEditField(
                    label: "Objective",
                    briefReasonPlaceholder: viewModel.adminOvertimeDetail?.objective ?? "",
                    briefReason: .constant(""),
                    isViewOnly: true
                )
            }
            .padding()
            .padding(.top, 20)
            .background(.whi)
            .cornerRadius(15)
        }
    }
    
    // MARK: - Helper Functions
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
            NotificationOvertimeDetail(role: .student, notificationRelateId: "")
                .environmentObject(LanguageManager.shared)
        }
    }
}
