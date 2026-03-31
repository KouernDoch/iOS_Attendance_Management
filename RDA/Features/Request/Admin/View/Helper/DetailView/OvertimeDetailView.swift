//
//  OvertimeDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 11/3/25.
//

import SwiftUI

struct OvertimeDetailView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme

    var role: UserRoles
    var overtimeId: String

    @ObservedObject var adminOvertimeViewModel: AdminOvertimeViewModel
    @StateObject private var alert = NativeAlertManager.shared

    private struct MemberSheetItem: Identifiable {
        let id: String
        let member: StudentsWithOvertime
    }

    @State private var selectedMemberSheetItem: MemberSheetItem?

    @State private var hasLoaded = false

    // MARK: - Derived

    private var detail: AdminOTItemPayload? {
        adminOvertimeViewModel.overtimeDetailResponse
    }

    private var currentStatus: Status {
        detail?.status ?? .pending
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

    private var isPending: Bool { currentStatus == .pending }

    private var instructorNames: String {
        guard let instructors = detail?.instructor, !instructors.isEmpty else { return "—" }
        let names = instructors.map(\.fullName).filter { !$0.isEmpty }
        guard !names.isEmpty else { return "—" }

        if names.count == 1 { return names[0] }
        if names.count == 2 { return "\(names[0]),\n\(names[1])" }
        return "\(names[0]),\n\(names[1]) +\(names.count - 2)"
    }

    private var durationText: String {
        calculateDuration(start: detail?.startTime ?? "", end: detail?.endTime ?? "")
    }

    private var dutyTypeText: String {
        guard let d = detail else { return "—" }
        return d.isWeekday ? "Week Day" : "Weekend"
    }

    // MARK: - Body

    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                if adminOvertimeViewModel.isLoading || detail == nil {
                    NotificationDetailSkeletonView(geometry: geometry)
                } else {
                    VStack(spacing: 0) {
//                        heroHeader(geometry: geometry)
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
                adminOvertimeViewModel.getOvertimeByID(overtimeID: overtimeId)
            }
            .onChange(of: adminOvertimeViewModel.isUpdateStatusSuccess) { _, newValue in
                if newValue {
                    adminOvertimeViewModel.resetUpdateSuccess()
                    dismiss()
                }
            }
        }
        .sheet(item: $selectedMemberSheetItem) { item in
            memberInfoSheet(member: item.member)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Hero Header

//    @ViewBuilder
//    private func heroHeader(geometry: GeometryProxy) -> some View {
//        ZStack(alignment: .bottom) {
//            HStack(spacing: 14) {
//                ZStack {
//                    Circle()
//                        .fill(Color.white.opacity(0.18))
//                        .frame(width: geometry.size.width * 0.14,
//                               height: geometry.size.width * 0.14)
//                        .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 2))
//                    Image(systemName: "gauge.with.needle")
//                        .font(.system(size: geometry.size.width * 0.055, weight: .bold))
//                        .foregroundStyle(.white)
//                }
//
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(instructorNames)
//                        .font(.custom(languageManager.getFont(), size: 16))
//                        .fontWeight(.bold)
//                        .foregroundStyle(.white)
//                        .lineLimit(2)
//
//                    HStack(spacing: 5) {
//                        Image(systemName: "person.2.fill")
//                            .font(.system(size: 11))
//                            .foregroundStyle(.white.opacity(0.8))
//                        Text("\(detail?.totalStudentOvertimes ?? 0) \(languageManager.localizedString(forKey: "Attendances"))")
//                            .font(.custom(languageManager.getFont(), size: 13))
//                            .foregroundStyle(.white.opacity(0.85))
//                    }
//                }
//
//                Spacer()
//            }
//            .padding(.horizontal, 20)
//            .padding(.bottom, 20)
//        }
//    }

    // MARK: - Content Section

    @ViewBuilder
    private func contentSection(geometry: GeometryProxy) -> some View {
        VStack(spacing: 14) {


            detailCard {
                VStack(alignment: .leading, spacing: 14) {
                    sectionHeader(title: "Overtime Information", icon: "gauge.with.needle.fill")
                    instructorStandbyInfoTile()

                    HStack(spacing: 10) {
                        infoTile(label: "Date",  value: formattedDate(detail?.dutyDate ?? ""),
                                 icon: "calendar",             color: statusColor)
                        infoTile(label: "type",  value: dutyTypeText,
                                 icon: "circle.grid.2x2.fill", color: statusColor)
                    }

                    Divider()

                    HStack(spacing: 10) {
                        infoTile(label: "start_at", value: detail?.startTime ?? "—",
                                 icon: "clock",      color: .secon)
                        infoTile(label: "end_at",   value: detail?.endTime   ?? "—",
                                 icon: "clock.fill", color: .secon)
                    }

                    Divider()

                    infoTile(label: "duration",
                             value: durationText,
                             icon: "hourglass",
                             color: .secon)
                }
            }

            detailCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        sectionHeader(title: "Member", icon: "person.2.fill")
                        Spacer()
                        Text("\(detail?.totalStudentOvertimes ?? 0)")
                            .font(.custom(languageManager.getFont(), size: 12))
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(statusColor))
                    }

                    let members = detail?.studentsWithOvertime ?? []
                    if members.isEmpty {
                        Text("No members")
                            .font(.custom(languageManager.getFont(), size: 14))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(members.enumerated()), id: \.element.overtimeID) { index, member in
                                memberRow(member: member)
                                if index < members.count - 1 {
                                    Divider().padding(.leading, 58)
                                }
                            }
                        }
                    }
                }
            }

            if isPending {
                HStack(spacing: 12) {
                    actionButton(title: "Reject", icon: "xmark", color: .error) {
                        presentRejectAlert()
                    }
                    actionButton(title: "Approve", icon: "checkmark", color: .prime) {
                        let req = AdminPermissionRequest(responseDialog: "")
                        if detail?.isApproved == true {
                            adminOvertimeViewModel.updateOvertimeStatus(
                                overtimeID: overtimeId, status: .approved, responseDialog: req)
                        } else {
                            adminOvertimeViewModel.updateStaffOvertimeStatus(
                                overtimeID: overtimeId, status: .approved, responseDialog: req)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }

            Spacer(minLength: 32)
        }
        .padding(.top, 16)
    }

    // MARK: - Member Row

    @ViewBuilder
    private func memberRow(member: StudentsWithOvertime) -> some View {
        Button {
            selectedMemberSheetItem = MemberSheetItem(id: member.overtimeID, member: member)
        } label: {
            HStack(spacing: 12) {
                KFImageView(imageUrl: member.currentUser.userInfo.imageURL ?? "", size: 42)
                    .overlay(Circle().stroke(statusColor.opacity(0.3), lineWidth: 1.5))

                VStack(alignment: .leading, spacing: 3) {
                    Text(member.currentUser.fullName)
                        .font(.custom(languageManager.getFont(), size: 14))
                        .fontWeight(.semibold)
                        .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                        .lineLimit(1)

                    Text(member.objective)
                        .font(.custom(languageManager.getFont(), size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
//                    Text(formattedDate(member.requestTime))
//                        .font(.custom(languageManager.getFont(), size: 11))
//                        .foregroundStyle(.secondary)

                    Text(member.duration.formattedOnlyHourly())
                        .font(.custom(languageManager.getFont(), size: 11))
                        .fontWeight(.semibold)
                        .foregroundStyle(statusColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(statusColor.opacity(0.12)))
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Member Popup

    @ViewBuilder
    private func memberInfoSheet(member: StudentsWithOvertime) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                detailCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 12) {
                            KFImageView(imageUrl: member.currentUser.userInfo.imageURL ?? "", size: 52)
                                .overlay(Circle().stroke(statusColor.opacity(0.3), lineWidth: 1.5))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(member.currentUser.fullName)
                                    .font(.custom(languageManager.getFont(), size: 16))
                                    .fontWeight(.bold)
                                    .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                                    .lineLimit(1)

                                Text(member.currentUser.userInfo.username)
                                    .font(.custom(languageManager.getFont(), size: 13))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }

                            Spacer()

                            Button {
                        selectedMemberSheetItem = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }

                        Divider()

                        sectionHeader(title: "Overtime Information", icon: "doc.text.fill")

                        HStack(spacing: 10) {
                            infoTile(
                                label: "name",
                                value: member.currentUser.fullName,
                                icon: "person.fill",
                                color: statusColor
                            )
                            infoTile(
                                label: "Role",
                                value: member.currentUser.userInfo.role.capitalized,
                                icon: "person.badge.key.fill",
                                color: statusColor
                            )
                        }

                        HStack(spacing: 10) {
                            infoTile(
                                label: "Date",
                                value: formattedDate(detail?.dutyDate ?? ""),
                                icon: "calendar",
                                color: .secon
                            )
                            infoTile(
                                label: "duration",
                                value: member.duration.formattedOnlyHourly(),
                                icon: "hourglass",
                                color: .secon
                            )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Label(languageManager.localizedString(forKey: "reason"), systemImage: "note.text")
                                .font(.custom(languageManager.getFont(), size: 11))
                                .fontWeight(.medium)
                                .foregroundStyle(.secon)

                            Text(member.objective.isEmpty ? "—" : member.objective)
                                .font(.custom(languageManager.getFont(), size: 13))
                                .fontWeight(.semibold)
                                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(colorScheme == .dark ? Color(white: 0.17) : Color.secon.opacity(0.06))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.secon.opacity(0.2), lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.top, 6)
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
    private func instructorStandbyInfoTile() -> some View {
        let instructors = (detail?.instructor ?? []).filter {
            !$0.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        let visible = Array(instructors.prefix(4))
        let overflow = instructors.count - visible.count
        let avatarSize: CGFloat = 38
        let ringColor: Color = colorScheme == .dark
            ? Color(white: 0.11)
            : Color(UIColor.secondarySystemGroupedBackground)

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                if instructors.isEmpty {
                    Circle()
                        .fill(statusColor.opacity(0.14))
                        .frame(width: avatarSize, height: avatarSize)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(statusColor)
                        )
                } else {
                    HStack(spacing: -12) {
                        ForEach(Array(visible.enumerated()), id: \.offset) { index, instructor in
                            KFImageView(imageUrl: instructor.userInfo.imageURL, size: avatarSize)
                                .overlay(Circle().stroke(ringColor, lineWidth: 2))
                                .zIndex(Double(visible.count - index))
                        }
                        if overflow > 0 {
                            Text("+\(overflow)")
                                .font(.custom(languageManager.getFont(), size: 11))
                                .fontWeight(.bold)
                                .foregroundStyle(.secondary)
                                .frame(width: avatarSize, height: avatarSize)
                                .background(
                                    Circle().fill(colorScheme == .dark
                                                  ? Color(white: 0.2)
                                                  : Color(UIColor.tertiarySystemFill))
                                )
                                .overlay(Circle().stroke(ringColor, lineWidth: 2))
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(instructors.isEmpty ? "No instructor" : instructors.map(\.fullName).joined(separator: ", "))
                        .font(.custom(languageManager.getFont(), size: 15))
                        .fontWeight(.semibold)
                        .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
//                        .lineLimit(2)
                        .minimumScaleFactor(0.88)

                    Text(languageManager.localizedString(forKey: "Instructor Standby"))
                        .font(.custom(languageManager.getFont(), size: 12))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)
//
//                HStack(spacing: 4) {
//                    Image(systemName: statusIcon)
//                        .font(.system(size: 10, weight: .bold))
//                    Text(languageManager.localizedString(forKey: currentStatus.rawValue))
//                        .font(.custom(languageManager.getFont(), size: 11))
//                        .fontWeight(.semibold)
//                }
//                .foregroundStyle(statusColor)
//                .padding(.horizontal, 10)
//                .padding(.vertical, 6)
//                .background(statusColor.opacity(0.14), in: Capsule())
            }

            Divider().opacity(0.45)
        }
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
            .background(RoundedRectangle(cornerRadius: 14).fill(color))
            .shadow(color: color.opacity(0.35), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func formattedDate(_ raw: String) -> String {
        let formats = ["yyyy-MM-dd", "dd MMMM yyyy", "dd MMM yyyy"]
        let out = DateFormatter()
        out.dateFormat = "dd MMM yyyy"
        out.locale = Locale(identifier: "en_US_POSIX")
        for fmt in formats {
            let f = DateFormatter(); f.dateFormat = fmt
            f.locale = Locale(identifier: "en_US_POSIX")
            if let d = f.date(from: raw) { return out.string(from: d) }
        }
        return raw
    }

    private func formattedSheetDate(_ raw: String) -> String {
        let formats = ["yyyy-MM-dd", "dd MMMM yyyy", "dd MMM yyyy"]
        let out = DateFormatter()
        out.dateFormat = "dd-MM-yyyy"
        out.locale = Locale(identifier: "en_US_POSIX")
        for fmt in formats {
            let f = DateFormatter()
            f.dateFormat = fmt
            f.locale = Locale(identifier: "en_US_POSIX")
            if let d = f.date(from: raw) { return out.string(from: d) }
        }
        return raw
    }

    private func calculateDuration(start: String, end: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        guard let s = formatter.date(from: start),
              let e = formatter.date(from: end) else { return "—" }
        let diff = Calendar.current.dateComponents([.hour, .minute], from: s, to: e)
        let h = diff.hour ?? 0
        let m = diff.minute ?? 0
        if h == 0 { return "\(m)m" }
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    private func presentRejectAlert() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            guard
                let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                let rootVC = windowScene.windows.first?.rootViewController
            else { return }

            let ac = UIAlertController(
                title:   languageManager.localizedString(forKey: "reject_overtime_request"),
                message: languageManager.localizedString(forKey: "please_provide_reason_for_rejection"),
                preferredStyle: .alert
            )
            ac.addTextField { tf in
                tf.placeholder = languageManager.localizedString(forKey: "enter_reason")
                tf.autocapitalizationType = .sentences
                tf.autocorrectionType = .yes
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
                if self.detail?.isApproved == true {
                    self.adminOvertimeViewModel.updateOvertimeStatus(
                        overtimeID: self.overtimeId, status: .rejected, responseDialog: req)
                } else {
                    self.adminOvertimeViewModel.updateStaffOvertimeStatus(
                        overtimeID: self.overtimeId, status: .rejected, responseDialog: req)
                }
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
            Text(languageManager.localizedString(forKey: "overtime_detail"))
                .font(.custom(languageManager.getFont(), size: 16))
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    NavigationStack {
        OvertimeDetailView(
            role: .admin,
            overtimeId: "1223333",
            adminOvertimeViewModel: AdminOvertimeViewModel()
        )
        .environmentObject(LanguageManager.shared)
    }
}
