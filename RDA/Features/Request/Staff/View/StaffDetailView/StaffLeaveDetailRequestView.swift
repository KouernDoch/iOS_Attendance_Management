//
//  LeaveDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct StaffLeaveDetailRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme

    var requestDetailType = "Overtime"
    var reasonType: String = "Reason For Leave"
    var role: UserRoles

    @State private var showPicker         = false
    @State private var isEdit             = false
    @State private var isDelete           = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker  = false

    var status: Status = .pending

    var leaveId: String = ""
    @ObservedObject var leaveViewModel: StaffLeaveRequestViewModel
    @StateObject private var alert = NativeAlertManager.shared

    @State private var showAlert   = false
    @State private var alertTitle  = ""
    @State private var alertMessage = ""
    @State private var isSuccess   = false

    var isNotification: Bool = false

    // MARK: - Derived

    private var currentStatus: Status {
        leaveViewModel.leaveRequestDetailResponse?.statusType ?? status
    }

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

    // MARK: - Body

    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                if leaveViewModel.isLoading {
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
            .onChange(of: isEdit) { _, newValue in
                if newValue {
                    let resp = leaveViewModel.leaveRequestDetailResponse
                    leaveViewModel.category    = resp?.leaveType ?? ""
                    leaveViewModel.startDate   = resp?.startedDate.toRequestDutyDate() ?? Date()
                    leaveViewModel.endDate     = resp?.endedDate.toRequestDutyDate()   ?? Date()
                    leaveViewModel.shiftType   = resp?.shiftType ?? .defaultValue
                    leaveViewModel.briefReason = resp?.reason    ?? ""
                }
            }
            .onChange(of: leaveViewModel.isPostSuccess) { _, newValue in
                if newValue && isEdit {
                    isSuccess    = true
                    alertTitle   = "Successfully"
                    alertMessage = "Your leave request has been updated."
                    showAlert    = true
                    isEdit       = false
                    leaveViewModel.briefReason = ""
                    leaveViewModel.category    = ""
                    leaveViewModel.shiftType   = .defaultValue
                    leaveViewModel.startDate   = Date.now
                    leaveViewModel.endDate     = Date.now
                    leaveViewModel.resetPostSuccess()
                }
            }
            .onReceive(leaveViewModel.$errorResponse) { errorResp in
                guard let errorResp else { return }
                isSuccess    = false
                alertTitle   = "Error"
                alertMessage = errorResp.errors.errorMessage
                showAlert    = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    leaveViewModel.errorResponse = nil
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") { if isSuccess { dismiss() } }
            } message: {
                Text(alertMessage)
            }
            .onAppear {
                leaveViewModel.getLeaveRequestById(leaveId: leaveId)
            }
        }
    }

    // MARK: - Hero Header

    @ViewBuilder
    private func heroHeader(geometry: GeometryProxy) -> some View {
        let detail = leaveViewModel.leaveRequestDetailResponse

        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [statusColor.opacity(0.92), statusColor.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: geometry.size.height * 0.29)

            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 200)
                .offset(x: geometry.size.width * 0.35, y: -18)

            Circle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 120)
                .offset(x: -geometry.size.width * 0.32, y: 28)

            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 70)
                .offset(x: geometry.size.width * 0.08, y: 38)

            HStack(spacing: 14) {
                KFImageView(
                    imageUrl: detail?.appUser?.userInfo.imageURL ?? "",
                    size: geometry.size.width * 0.14
                )
                .overlay(Circle().stroke(Color.white.opacity(0.7), lineWidth: 2.5))
                .shadow(color: .black.opacity(0.18), radius: 5, x: 0, y: 2)

                VStack(alignment: .leading, spacing: 4) {
                    Text(detail?.appUser?.fullName ?? "—")
                        .font(.custom(languageManager.getFont(), size: 17))
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(detail?.appUser?.className ?? "")
                        .font(.custom(languageManager.getFont(), size: 13))
                        .foregroundStyle(.white.opacity(0.82))

                    if let startDate = detail?.startedDate {
                        Label(formattedDisplayDate(startDate), systemImage: "calendar.badge.clock")
                            .font(.custom(languageManager.getFont(), size: 11))
                            .foregroundStyle(.white.opacity(0.65))
                    }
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
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .clipShape(HeroBottomCurveShape())
        .shadow(color: statusColor.opacity(0.22), radius: 14, x: 0, y: 7)
    }

    // MARK: - Content Section

    @ViewBuilder
    private func contentSection(geometry: GeometryProxy) -> some View {
        let detail = leaveViewModel.leaveRequestDetailResponse

        VStack(spacing: 14) {

            // Request Information
            detailCard {
                VStack(alignment: .leading, spacing: 14) {
                    sectionHeader(title: "Request Information", icon: "doc.text.fill")

                    if isEdit {
                        editDateFields(geometry: geometry)
                    } else {
                        HStack(spacing: 10) {
                            infoTile(
                                label: "Start Date",
                                value: formattedDisplayDate(detail?.startedDate ?? ""),
                                icon: "calendar",
                                color: statusColor
                            )
                            infoTile(
                                label: "End Date",
                                value: formattedDisplayDate(detail?.endedDate ?? ""),
                                icon: "calendar",
                                color: statusColor
                            )
                        }

                        Divider()

                        HStack(spacing: 10) {
                            infoTile(
                                label: "Duration",
                                value: calculateDuration(
                                    startedDate: detail?.startedDate ?? "",
                                    endedDate:   detail?.endedDate   ?? ""
                                ),
                                icon: "clock.arrow.circlepath",
                                color: .secon
                            )
                            infoTile(
                                label: "Shift",
                                value: detail?.shiftType.rawValue.toReadableTitle() ?? "—",
                                icon: "sun.max.fill",
                                color: .secon
                            )
                        }

                        if let leaveType = detail?.leaveType, !leaveType.isEmpty {
                            Divider()
                            leaveTypeTile(leaveType: leaveType)
                        }
                    }
                }
            }

            // Reason
            detailCard {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeader(title: reasonType, icon: "text.alignleft")

                    if isEdit {
                        TextEditField(
                            label: reasonType,
                            briefReasonPlaceholder: detail?.reason ?? "",
                            briefReason: $leaveViewModel.briefReason,
                            isViewOnly: false,
                            height: 180
                        )
                    } else {
                        Text(detail?.reason ?? "—")
                            .font(.custom(languageManager.getFont(), size: 14))
                            .foregroundStyle(colorScheme == .dark ? .white.opacity(0.85) : Color(.label))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(colorScheme == .dark
                                          ? Color(white: 0.14)
                                          : Color(UIColor.secondarySystemGroupedBackground))
                            )
                    }
                }
            }

            // Reject reason
            if currentStatus == .rejected {
                detailCard {
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader(title: "Reject Reason",
                                      icon: "exclamationmark.bubble.fill",
                                      color: .error)
                        HStack(spacing: 0) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.error)
                                .frame(width: 4)
                                .padding(.vertical, 6)
                            Text(detail?.adminResponseDTO?.responseDialog ?? "—")
                                .font(.custom(languageManager.getFont(), size: 14))
                                .foregroundStyle(colorScheme == .dark ? .white.opacity(0.85) : Color(.label))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 12)
                                .padding(.trailing, 14)
                                .padding(.vertical, 14)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.error.opacity(0.06))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.error.opacity(0.18), lineWidth: 1)
                        )
                    }
                }
            }

            // Submit button in edit mode
            if isEdit {
                CustomSubmitRequestButton(
                    iconUrl: "paperplane.fill",
                    title: "Submit Request",
                    isFormValid: leaveViewModel.isValid,
                    isLoading: leaveViewModel.isPostSuccess
                ) {
                    let leaveRequest = StaffLeaveRequest(
                        startedDate: leaveViewModel.startDate.toRequestDateStringFormat(),
                        endedDate:   leaveViewModel.endDate.toRequestDateStringFormat(),
                        reason:      leaveViewModel.briefReason
                    )
                    leaveViewModel.updateLeaveRequest(
                        leaveId: leaveId,
                        categoryType: leaveViewModel.category,
                        shiftType: leaveViewModel.shiftType,
                        leaveRequest: leaveRequest
                    )
                }
                .padding(.horizontal, 16)
            }

            Spacer(minLength: 32)
        }
        .padding(.top, 16)
    }

    // MARK: - Edit Date Fields

    @ViewBuilder
    private func editDateFields(geometry: GeometryProxy) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(
                languageManager.localizedString(forKey: "Category"),
                systemImage: "tag"
            )
            .font(.custom(languageManager.getFont(), size: 13))
            .fontWeight(.semibold)
            .foregroundStyle(.secondary)

            CategorySelectionPopup(
                selectedCategory: $leaveViewModel.category,
                geometry: geometry,
                typeRequest: "Leave Request"
            )
        }

        HStack(spacing: 10) {
            VStack {
                CalendaLabel(
                    label: "Start Date",
                    selectedDate: $leaveViewModel.startDate,
                    showDatePicker: $showStartDatePicker,
                    isDateSelected: true
                )
            }
            .popover(isPresented: $showStartDatePicker, attachmentAnchor: .point(.bottomTrailing)) {
                DatePickerPopup(isPresented: $showStartDatePicker, selectedDate: $leaveViewModel.startDate)
                    .frame(minWidth: 300)
                    .presentationCompactAdaptation(.popover)
            }

            VStack {
                CalendaLabel(
                    label: "End Date",
                    selectedDate: $leaveViewModel.endDate,
                    showDatePicker: $showEndDatePicker,
                    isDateSelected: true
                )
            }
            .popover(isPresented: $showEndDatePicker, attachmentAnchor: .point(.bottomTrailing)) {
                DatePickerPopup(isPresented: $showEndDatePicker, selectedDate: $leaveViewModel.endDate)
                    .frame(minWidth: 300)
                    .presentationCompactAdaptation(.popover)
            }
        }

        VStack(alignment: .leading, spacing: 2) {
            if leaveViewModel.isWeekend(leaveViewModel.startDate) || leaveViewModel.isWeekend(leaveViewModel.endDate) {
                Label("Cannot request leave on weekend", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.error)
            }
            if !leaveViewModel.isStartBeforeOrEqualEnd {
                Label("Start date must be before or equal to end date", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.error)
            }
        }

        VStack(alignment: .leading, spacing: 10) {
            Label(
                languageManager.localizedString(forKey: "Shift"),
                systemImage: "sun.max.fill"
            )
            .font(.custom(languageManager.getFont(), size: 13))
            .fontWeight(.semibold)
            .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                TickLabelView(shiftType: $leaveViewModel.shiftType, label: .morning)
                TickLabelView(shiftType: $leaveViewModel.shiftType, label: .afternoon)
                TickLabelView(shiftType: $leaveViewModel.shiftType, label: .fullday)
            }
        }
    }

    // MARK: - Reusable Sub-views

    @ViewBuilder
    private func leaveTypeTile(leaveType: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "tag.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(statusColor)
                .frame(width: 36, height: 36)
                .background(statusColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) {
                Text(languageManager.localizedString(forKey: "Request Type"))
                    .font(.custom(languageManager.getFont(), size: 11))
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                Text(leaveType)
                    .font(.custom(languageManager.getFont(), size: 14))
                    .fontWeight(.semibold)
                    .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                    .lineLimit(1)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color(white: 0.17) : statusColor.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(statusColor.opacity(0.18), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func detailCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(colorScheme == .dark
                      ? Color(white: 0.11)
                      : Color(UIColor.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.055), radius: 6, x: 0, y: 2)
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func sectionHeader(title: String, icon: String, color: Color = .secon) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 28, height: 28)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))
            Text(languageManager.localizedString(forKey: title))
                .font(.custom(languageManager.getFont(), size: 13))
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func infoTile(label: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(languageManager.localizedString(forKey: label), systemImage: icon)
                .font(.custom(languageManager.getFont(), size: 11))
                .fontWeight(.medium)
                .foregroundStyle(color)

            Text(value.isEmpty ? "—" : value)
                .font(.custom(languageManager.getFont(), size: 14))
                .fontWeight(.semibold)
                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .dark ? Color(white: 0.17) : color.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.18), lineWidth: 1)
        )
    }

    // MARK: - Helpers

    private func formattedDisplayDate(_ raw: String) -> String {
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

    private func calculateDuration(startedDate: String, endedDate: String) -> String {
        let formats = ["yyyy-MM-dd", "dd MMMM yyyy", "dd MMM yyyy"]
        let locale = Locale(identifier: "en_US_POSIX")
        var start: Date?
        var end: Date?
        for fmt in formats {
            let f = DateFormatter(); f.dateFormat = fmt; f.locale = locale
            if start == nil { start = f.date(from: startedDate) }
            if end == nil   { end   = f.date(from: endedDate)   }
            if start != nil && end != nil { break }
        }
        guard let s = start, let e = end else { return "" }
        let days = (Calendar.current.dateComponents([.day], from: s, to: e).day ?? 0) + 1
        return days == 1 ? "1 day" : "\(days) days"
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
            Text(languageManager.localizedString(forKey: "Leave Detail"))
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
                            isEdit.toggle()
                            isDelete = false
                            showPicker = false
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
                                alert.showConfirmation(
                                    title:        LanguageManager.shared.localizedString(forKey: "are_you_sure_to_delete_leave_request"),
                                    message:      LanguageManager.shared.localizedString(forKey: "this_will_delete_the_leave_request_record"),
                                    confirmTitle: languageManager.localizedString(forKey: "ok"),
                                    cancelTitle:  languageManager.localizedString(forKey: "cancel"),
                                    confirmAction: {
                                        leaveViewModel.deleteLeaveRequestById(leaveId: leaveId)
                                        isEdit    = false
                                        isDelete  = true
                                        showPicker = false
                                        dismiss()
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

private struct HeroBottomCurveShape: Shape {
    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 28
        var path = Path()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addArc(
            center: CGPoint(x: rect.maxX - r, y: rect.maxY - r),
            radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
        )
        path.addLine(to: CGPoint(x: r, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: r, y: rect.maxY - r),
            radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack {
        StaffLeaveDetailRequestView(role: UserRoles.staff, leaveId: "", leaveViewModel: StaffLeaveRequestViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
