//
//  LeaveDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/30/25.
//

import SwiftUI

struct LeaveDetailView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme

    var requestDetailType = "leave_request1"
    var reasonType: String = "Brief Reason"
    var role: UserRoles
    var status: Status = .rejected
    var leaveId: String = ""
    var shiftType : ShiftType = .defaultValue

    @ObservedObject var adminLeaveViewModel: AdminLeaveRequestViewModel
    @StateObject private var alert = NativeAlertManager.shared

    @State private var hasLoaded = false

    // MARK: - Derived

    private var currentStatus: Status {
        adminLeaveViewModel.adminLeaveDetailResponse?.statusType ?? status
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

    var leaveDays: Double {
        calculateLeaveDays(
            startDate: adminLeaveViewModel.adminLeaveDetailResponse?.startedDate ?? " ",
            endDate: adminLeaveViewModel.adminLeaveDetailResponse?.endedDate ?? " ",
            shift: ShiftType(rawValue: adminLeaveViewModel.adminLeaveDetailResponse?.shiftType ?? " ") ?? shiftType
        )
    }

    var durationText: String {
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 1
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: leaveDays)) ?? "\(leaveDays)"
    }
    
    func calculateLeaveDays(
        startDate: String,
        endDate: String,
        shift: ShiftType
    ) -> Double {
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let start = formatter.date(from: startDate),
              let end = formatter.date(from: endDate) else {
            return 0
        }
        
        let calendar = Calendar.current
        let startDateObj = min(start, end)
        let endDateObj = max(start, end)
        
        var currentDate = startDateObj
        var workingDays = 0
        
        while currentDate <= endDateObj {
            let weekday = calendar.component(.weekday, from: currentDate)
            if weekday != 1 && weekday != 7 { // exclude Sunday & Saturday
                workingDays += 1
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        var total = Double(workingDays)
        
        if shift == .morning || shift == .afternoon {
            total -= 0.5
        }
        
        return total
    }

    private var isPending: Bool { currentStatus == .pending }

    // MARK: - Body

    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                if adminLeaveViewModel.isLoading {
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
            .onAppear {
                guard !hasLoaded else { return }
                hasLoaded = true
                adminLeaveViewModel.getRequestLeaveByID(leaveID: leaveId)
            }
            .onChange(of: adminLeaveViewModel.isUpdateSuccess) { _, newValue in
                if newValue {
                    adminLeaveViewModel.resetUpdateSuccess()
                    dismiss()
                }
            }
        }
    }

    // MARK: - Hero Header

    @ViewBuilder
    private func heroHeader(geometry: GeometryProxy) -> some View {
        let detail = adminLeaveViewModel.adminLeaveDetailResponse

        let studentClass: String = {
            let role = detail?.appUser.userInfo.role?.lowercased()
            return role == "student"
                ? (detail?.appUser.className ?? "")
                : (detail?.appUser.className ?? "IT Instructor")
        }()

        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [statusColor.opacity(0.88), statusColor.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: geometry.size.height * 0.26)

            // Decorative circles
            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 190)
                .offset(x: geometry.size.width * 0.35, y: -18)

            Circle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 110)
                .offset(x: -geometry.size.width * 0.32, y: 28)

            // Profile row
            HStack(spacing: 14) {
                KFImageView(
                    imageUrl: detail?.appUser.userInfo.imageURL ?? "",
                    size: geometry.size.width * 0.14
                )
                .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 2))

                VStack(alignment: .leading, spacing: 3) {
                    Text(detail?.appUser.fullName ?? "—")
                        .font(.custom(languageManager.getFont(), size: 17))
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(studentClass)
                        .font(.custom(languageManager.getFont(), size: 13))
                        .foregroundStyle(.white.opacity(0.82))
                }

                Spacer()

                // Status badge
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
        let detail = adminLeaveViewModel.adminLeaveDetailResponse

        VStack(spacing: 14) {

            // Request Information card
            detailCard {
                VStack(alignment: .leading, spacing: 14) {
                    sectionHeader(
                        title: languageManager.localizedString(forKey: requestDetailType),
                        icon: "doc.text.fill"
                    )

                    HStack(spacing: 10) {
                        infoTile(
                            label: "start_date",
                            value: formattedDate(detail?.startedDate ?? ""),
                            icon: "calendar",
                            color: statusColor
                        )
                        infoTile(
                            label: "end_date",
                            value: formattedDate(detail?.endedDate ?? ""),
                            icon: "calendar",
                            color: statusColor
                        )
                    }

                    Divider()

                    HStack(spacing: 10) {
                        infoTile(
                            label: "duration",
                            value: "\(durationText) day",
                            icon: "clock.arrow.circlepath",
                            color: .secon
                        )
                        infoTile(
                            label: "Shift",
                            value: detail?.shiftType ?? "—",
                            icon: "sun.max.fill",
                            color: .secon
                        )
                    }
                }
            }

            // Reason card
            detailCard {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeader(title: "reason", icon: "text.alignleft")

                    Text(detail?.reason ?? "—")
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

            // Approve / Reject action buttons (pending only)
            if isPending {
                HStack(spacing: 12) {
                    actionButton(
                        title: "Reject",
                        icon: "xmark",
                        color: .error
                    ) {
                        presentRejectAlert()
                    }

                    actionButton(
                        title: "Approve",
                        icon: "checkmark",
                        color: .prime
                    ) {
                        let req = AdminPermissionRequest(responseDialog: "")
                        adminLeaveViewModel.updateStatus(
                            permissionId: leaveId,
                            statusType: .approved,
                            responseDialog: req
                        )
                    }
                }
                .padding(.horizontal, 16)
            }

            Spacer(minLength: 32)
        }
        .padding(.top, 16)
    }

    // MARK: - Reusable sub-views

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
                .fill(colorScheme == .dark
                      ? Color(white: 0.17)
                      : color.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func actionButton(
        title: String,
        icon: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 30, height: 30)
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(), size: 15))
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(color)
            )
            .shadow(color: color.opacity(0.35), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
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

    private func presentRejectAlert() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            guard
                let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                let rootVC = windowScene.windows.first?.rootViewController
            else { return }

            let ac = UIAlertController(
                title:   languageManager.localizedString(forKey: "reject_leave_request"),
                message: languageManager.localizedString(forKey: "please_provide_reason_for_rejection"),
                preferredStyle: .alert
            )
            ac.addTextField { tf in
                tf.placeholder = languageManager.localizedString(forKey: "enter_reason")
                tf.autocapitalizationType = .sentences
            }
            ac.addAction(UIAlertAction(
                title: languageManager.localizedString(forKey: "cancel"),
                style: .cancel
            ))
            ac.addAction(UIAlertAction(
                title: languageManager.localizedString(forKey: "Reject"),
                style: .destructive
            ) { _ in
                guard let reason = ac.textFields?.first?.text, !reason.isEmpty else { return }
                let req = AdminPermissionRequest(responseDialog: reason)
                adminLeaveViewModel.updateStatus(permissionId: leaveId, statusType: .rejected, responseDialog: req)
            })
            rootVC.present(ac, animated: true)
        }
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
            Text(languageManager.localizedString(forKey: "leave_detail"))
                .font(.custom(languageManager.getFont(), size: 16))
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    NavigationStack {
        LeaveDetailView(role: .admin, adminLeaveViewModel: AdminLeaveRequestViewModel())
            .environmentObject(LanguageManager.shared)
    }
}

