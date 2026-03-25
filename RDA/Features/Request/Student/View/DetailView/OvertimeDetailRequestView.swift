//
//  OverDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI

struct OvertimeDetailRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme

    var reasonType: String = "Objective"
    var role: String

    @State private var showPicker         = false
    @State private var isEdit             = false
    @State private var isDelete           = false
    @State private var showDatePicker     = false
    @State private var selectedDate       = Date()
    @State private var showStartTimePicker = false
    @State private var showEndTimePicker  = false
    @State private var selectedStartTime  = Date()
    @State private var selectedEndTime    = Date()
    @State private var briefReason        = ""
    @State private var isStartTimeSelected = false
    @State private var isEndTimeSelected  = false

    @State private var showAlert   = false
    @State private var alertTitle  = ""
    @State private var alertMessage = ""
    @State private var isSuccess   = false

    var status: Status = .pending
    var overtimeId: String = ""
    var isNotification = false

    @ObservedObject var overtimeViewModel: OvertimeRequestViewModel
    @StateObject private var alertManager = NativeAlertManager.shared
    @StateObject private var studentOTViewModel = StaffOvertimeViewModel()
    @StateObject private var adminOTViewModel   = AdminOvertimeViewModel()

    // MARK: - Derived

    private var detail: OvertimeDetailPayload? { overtimeViewModel.overtimeDetailPayload }

    private var currentStatus: Status { detail?.status ?? status }

    private var statusColor: Color {
        switch currentStatus {
        case .approved: return .prime
        case .rejected: return .error
        case .pending:  return .warning
        }
    }

    private var statusIcon: String {
        switch currentStatus {
        case .approved: return "checkmark.seal.fill"
        case .rejected: return "xmark.seal.fill"
        case .pending:  return "clock.fill"
        }
    }

    private var rejectReason: String {
        detail?.instructorStandbys.first?.adminResponseDTO?.responseDialog ?? "—"
    }

    private var dutyDate: String {
        detail?.instructorStandbys.first?.dutyDate ?? detail?.requestTime ?? "—"
    }

    private var instructorNames: String {
        let names = detail?.instructorStandbys.first?.instructor.compactMap { $0.fullName } ?? []
        return names.isEmpty ? "—" : names.joined(separator: ", ")
    }

    // Live duration while editing
    private var editDuration: String {
        guard isStartTimeSelected && isEndTimeSelected else { return "--:--" }
        let cal = Calendar.current
        let sh = cal.component(.hour, from: selectedStartTime)
        let sm = cal.component(.minute, from: selectedStartTime)
        let eh = cal.component(.hour, from: selectedEndTime)
        let em = cal.component(.minute, from: selectedEndTime)
        var diff = (eh * 60 + em) - (sh * 60 + sm)
        if diff < 0 { diff += 24 * 60 }
        // subtract break 12:00–13:30
        let bs = 12 * 60, be = 13 * 60 + 30
        let os = max(sh * 60 + sm, bs), oe = min(eh * 60 + em, be)
        if oe > os { diff -= (oe - os) }
        let h = diff / 60, m = diff % 60
        return "\(h)h \(m)m"
    }

    // MARK: - Body

    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                if overtimeViewModel.isLoading || detail == nil {
                    NotificationDetailSkeletonView(geometry: geometry)
                } else {
                    VStack(spacing: 0) {
                        heroHeader(geometry: geometry)
                        contentSection(geometry: geometry)
                    }
                }
            }
            .background(Color(colorScheme == .light
                              ? UIColor.systemGroupedBackground
                              : UIColor.systemBackground))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar { toolbarContent }
            .onTapGesture { hideKeyboard() }
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") { if isSuccess { dismiss() } }
            } message: {
                Text(alertMessage)
            }
            .task {
                await overtimeViewModel.getOvertimeById(overtimeId: overtimeId)
                adminOTViewModel.getAllStaffOTRequest(date: Date().toRequestDateStringFormat())
                if let standby = adminOTViewModel.overtimeStaffResponseList.first(where: {
                    $0.studentsWithOvertime.contains { $0.overtimeID == overtimeId }
                }) {
                    await studentOTViewModel.getStaffOvertimeById(staffId: standby.standbyInstructorID)
                }
            }
        }
    }

    // MARK: - Hero Header

    @ViewBuilder
    private func heroHeader(geometry: GeometryProxy) -> some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [statusColor.opacity(0.88), statusColor.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: geometry.size.height * 0.26)

            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 180)
                .offset(x: geometry.size.width * 0.35, y: -18)

            Circle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 110)
                .offset(x: -geometry.size.width * 0.32, y: 28)

            HStack(spacing: 14) {
                KFImageView(
                    imageUrl: detail?.currentUser?.userInfo.imageURL ?? "",
                    size: geometry.size.width * 0.14
                )
                .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 2))

                VStack(alignment: .leading, spacing: 3) {
                    Text(detail?.currentUser?.fullName ?? "—")
                        .font(.custom(languageManager.getFont(), size: 17))
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(detail?.className ?? "")
                        .font(.custom(languageManager.getFont(), size: 13))
                        .foregroundStyle(.white.opacity(0.82))
                }

                Spacer()

                HStack(spacing: 5) {
                    Image(systemName: statusIcon)
                        .font(.system(size: 11, weight: .bold))
                    Text(languageManager.localizedString(forKey: currentStatus.rawValue))
                        .font(.custom(languageManager.getFont(), size: 12))
                        .fontWeight(.bold)
                }
                .foregroundStyle(statusColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Content Section

    @ViewBuilder
    private func contentSection(geometry: GeometryProxy) -> some View {
        VStack(spacing: 14) {

            // Overtime Information
            detailCard {
                VStack(alignment: .leading, spacing: 14) {
                    sectionHeader(title: "Overtime Information", icon: "gauge.with.needle.fill")

                    if isEdit {
                        editTimeFields()
                    } else {
                        HStack(spacing: 10) {
                            infoTile(label: "start_at",
                                     value: detail?.startedTime ?? "—",
                                     icon: "clock",      color: statusColor)
                            infoTile(label: "end_at",
                                     value: detail?.endedTime   ?? "—",
                                     icon: "clock.fill", color: statusColor)
                        }
                    }

                    Divider()

                    if isEdit {
                        HStack(spacing: 10) {
                            infoTile(label: "duration", value: editDuration,
                                     icon: "hourglass", color: .secon)
                            VStack {
                                CalendaLabel(
                                    label: "Date",
                                    selectedDate: $selectedDate,
                                    showDatePicker: $showDatePicker,
                                    isDateSelected: true
                                )
                            }
                            .popover(isPresented: $showDatePicker, attachmentAnchor: .point(.bottom)) {
                                DatePickerPopup(isPresented: $showDatePicker, selectedDate: $selectedDate)
                                    .frame(minWidth: 300)
                                    .presentationCompactAdaptation(.popover)
                            }
                        }
                    } else {
                        HStack(spacing: 10) {
                            infoTile(label: "duration",
                                     value: detail?.duration.formattedDuration() ?? "—",
                                     icon: "hourglass", color: .secon)
                            infoTile(label: "Date",
                                     value: formattedDate(dutyDate),
                                     icon: "calendar",  color: .secon)
                        }

                        Divider()

                        infoTile(
                            label: "type",
                            value: (detail?.isWeekDay ?? false) ? "Week Day" : "Weekend",
                            icon: "circle.grid.2x2.fill",
                            color: statusColor
                        )
                    }
                }
            }

            // Instructor card (view-only)
            if !isEdit {
                detailCard {
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader(title: "Stand By Instructor", icon: "person.badge.clock.fill")
                        Text(instructorNames)
                            .font(.custom(languageManager.getFont(), size: 14))
                            .fontWeight(.semibold)
                            .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(colorScheme == .dark
                                          ? Color(white: 0.14)
                                          : Color(UIColor.secondarySystemGroupedBackground))
                            )
                    }
                }
            }

            // Objective
            detailCard {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeader(title: reasonType, icon: "text.alignleft")

                    if isEdit {
                        TextEditField(
                            label: reasonType,
                            briefReasonPlaceholder: detail?.objective ?? "",
                            briefReason: $briefReason,
                            isViewOnly: false,
                            height: 130
                        )
                    } else {
                        Text(detail?.objective ?? "—")
                            .font(.custom(languageManager.getFont(), size: 14))
                            .foregroundStyle(colorScheme == .dark ? .white.opacity(0.85) : Color(.label))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(colorScheme == .dark
                                          ? Color(white: 0.14)
                                          : Color(UIColor.secondarySystemGroupedBackground))
                            )
                    }
                }
            }

            // Reject reason (if rejected)
            if currentStatus == .rejected {
                detailCard {
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader(title: "Reject Reason",
                                      icon: "exclamationmark.bubble.fill",
                                      color: .error)
                        Text(rejectReason)
                            .font(.custom(languageManager.getFont(), size: 14))
                            .foregroundStyle(colorScheme == .dark ? .white.opacity(0.85) : Color(.label))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.error.opacity(0.08))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.error.opacity(0.2), lineWidth: 1)
                            )
                    }
                }
            }

            // Submit button in edit mode
            if isEdit {
                CustomSubmitRequestButton(
                    iconUrl: "paperplane.fill",
                    title: "Submit Request",
                    isFormValid: isFormValid()
                ) {
                    let request = UpdateOvertimeRequest(
                        requestDate: selectedDate.toRequestDateStringFormat(),
                        startedTime: selectedStartTime.toRequestTimeString(),
                        endedTime:   selectedEndTime.toRequestTimeString(),
                        objective:   briefReason.trimmingCharacters(in: .whitespaces)
                    )
                    Task {
                        await overtimeViewModel.updateOvertime(requestBody: request, overtimeId: overtimeId)
                        if overtimeViewModel.isUpdateSuccess?.status == "OK" {
                            isSuccess     = true
                            alertTitle    = "update overtime successfully"
                            alertMessage  = "your overtime request have been updated."
                            showAlert     = true
                        } else {
                            isSuccess     = false
                            alertTitle    = "warning update overtime"
                            alertMessage  = overtimeViewModel.errorMessage ?? "Something went wrong."
                            showAlert     = true
                        }
                    }
                }
                .padding(.horizontal, 16)
            }

            Spacer(minLength: 32)
        }
        .padding(.top, 16)
    }

    // MARK: - Edit Time Fields

    @ViewBuilder
    private func editTimeFields() -> some View {
        HStack(spacing: 10) {
            VStack {
                TimePickerLabel(
                    labelName: "Start Time",
                    selectedCheckInTime: $selectedStartTime,
                    isSelectedTime: $isStartTimeSelected,
                    showTimePicker: $showStartTimePicker
                )
            }
            .popover(isPresented: $showStartTimePicker, attachmentAnchor: .point(.bottomTrailing)) {
                TimePickerPopup(
                    isPresented: $showStartTimePicker,
                    selectedTime: $selectedStartTime,
                    isSelectedTime: $isStartTimeSelected
                )
                .frame(minWidth: 300)
                .presentationCompactAdaptation(.popover)
            }

            VStack {
                TimePickerLabel(
                    labelName: "End Time",
                    selectedCheckInTime: $selectedEndTime,
                    isSelectedTime: $isEndTimeSelected,
                    showTimePicker: $showEndTimePicker
                )
            }
            .popover(isPresented: $showEndTimePicker, attachmentAnchor: .point(.bottomLeading)) {
                TimePickerPopup(
                    isPresented: $showEndTimePicker,
                    selectedTime: $selectedEndTime,
                    isSelectedTime: $isEndTimeSelected
                )
                .frame(minWidth: 300)
                .presentationCompactAdaptation(.popover)
            }
        }
    }

    // MARK: - Reusable Sub-views

    @ViewBuilder
    private func detailCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark
                      ? Color(white: 0.11)
                      : Color(UIColor.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(colorScheme == .dark ? 0.18 : 0.09), lineWidth: 1)
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.04), radius: 4, x: 0, y: 2)
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func sectionHeader(title: String, icon: String, color: Color = .secon) -> some View {
        Label(languageManager.localizedString(forKey: title), systemImage: icon)
            .font(.custom(languageManager.getFont(), size: 13))
            .fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.bottom, 2)
    }

    @ViewBuilder
    private func infoTile(label: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(languageManager.localizedString(forKey: label), systemImage: icon)
                .font(.custom(languageManager.getFont(), size: 11))
                .fontWeight(.medium)
                .foregroundStyle(color)

            Text(value.isEmpty ? "—" : value)
                .font(.custom(languageManager.getFont(), size: 13))
                .fontWeight(.semibold)
                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(colorScheme == .dark ? Color(white: 0.17) : color.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Helpers

    private func formattedDate(_ raw: String) -> String {
        let formats = ["yyyy-MM-dd", "dd MMMM yyyy", "dd MMM yyyy"]
        let out = DateFormatter(); out.dateFormat = "dd MMM yyyy"
        out.locale = Locale(identifier: "en_US_POSIX")
        for fmt in formats {
            let f = DateFormatter(); f.dateFormat = fmt
            f.locale = Locale(identifier: "en_US_POSIX")
            if let d = f.date(from: raw) { return out.string(from: d) }
        }
        return raw
    }

    private func isFormValid() -> Bool {
        let trimmed = briefReason.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 10 && trimmed.count <= 255 else { return false }
        let today = Calendar.current.startOfDay(for: Date())
        guard Calendar.current.startOfDay(for: selectedDate) >= today else { return false }
        guard isStartTimeSelected, isEndTimeSelected else { return false }
        guard selectedEndTime > selectedStartTime else { return false }
        return true
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button { dismiss() } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 15, weight: .semibold))
                    Text(languageManager.localizedString(forKey: "Back"))
                        .font(.custom(languageManager.getFont(), size: 15))
                }
                .foregroundStyle(Color.primary)
            }
        }

        ToolbarItem(placement: .principal) {
            Text(languageManager.localizedString(forKey: "overtime_detail"))
                .font(.custom(languageManager.getFont(), size: 16))
                .fontWeight(.semibold)
        }

        if !isNotification && status == .pending {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showPicker.toggle() } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.primary)
                }
                .popover(isPresented: $showPicker, attachmentAnchor: .point(.bottom)) {
                    VStack(alignment: .leading, spacing: 0) {
                        Button {
                            showPicker = false
                            isEdit.toggle()
                            isDelete = false
                            if isEdit, let payload = detail {
                                if let start = payload.startedTime.toTimeDate() {
                                    selectedStartTime  = start
                                    isStartTimeSelected = true
                                }
                                if let end = payload.endedTime.toTimeDate() {
                                    selectedEndTime  = end
                                    isEndTimeSelected = true
                                }
                                if let reqDate = payload.requestTime.toRequestDate() {
                                    selectedDate = reqDate
                                }
                                briefReason = payload.objective
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "pencil.and.list.clipboard")
                                    .font(.system(size: 15))
                                    .foregroundStyle(.prime)
                                    .frame(width: 22)
                                Text(languageManager.localizedString(forKey: "Edit"))
                                    .font(.custom(languageManager.getFont(), size: 15))
                                    .foregroundStyle(Color(.label))
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }

                        Divider().padding(.horizontal, 16)

                        Button {
                            showPicker = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                alertManager.showConfirmation(
                                    title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_delete_overtime"),
                                    message: LanguageManager.shared.localizedString(forKey: "this_will_delete_the_overtime_record"),
                                    confirmTitle: languageManager.localizedString(forKey: "ok"),
                                    cancelTitle:  languageManager.localizedString(forKey: "cancel"),
                                    confirmAction: {
                                        Task {
                                            await overtimeViewModel.deleteOvertime(overtimeId: overtimeId)
                                            isDelete  = true
                                            isEdit    = false
                                            showPicker = false
                                            dismiss()
                                        }
                                    }
                                )
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "trash")
                                    .font(.system(size: 15))
                                    .foregroundStyle(.error)
                                    .frame(width: 22)
                                Text(languageManager.localizedString(forKey: "Delete"))
                                    .font(.custom(languageManager.getFont(), size: 15))
                                    .foregroundStyle(.error)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                    }
                    .frame(minWidth: 200)
                    .presentationCompactAdaptation(.popover)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        OvertimeDetailRequestView(role: "student", overtimeViewModel: OvertimeRequestViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
