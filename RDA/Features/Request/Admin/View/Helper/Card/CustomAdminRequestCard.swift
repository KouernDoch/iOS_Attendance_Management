//
//  CustomAdminRequestCard.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI
import UIKit
import Kingfisher

// MARK: - Protocol

protocol AllowedAdminViewModel: ObservableObject {
    func updateStatus(permissionId: String, statusType: Status, responseDialog: AdminPermissionRequest)
}

// MARK: - Card

struct CustomAdminRequestCard<T: AllowedAdminViewModel>: View {

    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    // Props
    var name: String = "N Chetra"
    var title: String = "Leave Request"
    var decs: String = ""
    var imageProfile: String = ""
    var endDate: String = "11 Dec 2025"
    var startDate: String = "10 Dec 2025"
    var role: String = "student"
    @Binding var status: Status
    var leaveID: String = ""
    @Binding var shiftType : ShiftType
    var permissionID: String = ""
    @ObservedObject var adminPermissionViewModel: T
    @Binding var isChangeStatus: Bool

    // State
    @State private var showStatusPopup = false
    @StateObject private var alert = NativeAlertManager.shared
   

    // MARK: Computed

    var statusColor: Color {
        switch status {
        case .approved: return .prime
        case .rejected:  return .error
        case .pending:   return .warning
        }
    }
    
    
    var leaveDays: Double {
        calculateLeaveDays(
            startDate: startDate,
            endDate: endDate,
            shift: shiftType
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
    
    
//    var durationText: String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "dd MMM yyyy"
//        formatter.locale = Locale(identifier: "en_US_POSIX")
//        
//        if let start = formatter.date(from: startDate),
//           let end = formatter.date(from: endDate) {
//            let days = Calendar.current.dateComponents([.day], from: start, to: end).day ?? 0
//            if days == 0 {
//                
//            }
//        }
//        return "< 1 hr"
//    }
//    
    

    var nextStatuses: [Status] {
        switch status {
        case .approved: return [.pending, .rejected]
        case .rejected:  return [.approved, .pending]
        case .pending:   return [.approved, .rejected]
        }
    }

    private var cardSurface: Color {
        colorScheme == .dark
            ? Color(uiColor: .secondarySystemGroupedBackground)
            : .whi
    }

    // MARK: Body

    var body: some View {
        VStack(spacing: 0) {
            personSection

            separatorLine(leadingInset: 76)

            requestSection

            separatorLine(leadingInset: 0)

            metaSection
        }
        .background(cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.42 : 0.08),
            radius: 18, x: 0, y: 7
        )
        .shadow(color: statusColor.opacity(0.16), radius: 10, x: 0, y: 3)
        .popover(isPresented: $showStatusPopup, attachmentAnchor: .point(.bottom)) {
            statusPopover
        }
    }

    // MARK: - Section 1: Person

    private var personSection: some View {
        HStack(alignment: .center, spacing: 12) {

            // Avatar with status ring
            ZStack {
                Circle()
                    .strokeBorder(statusColor.opacity(0.55), lineWidth: 2.5)
                    .frame(width: 54, height: 54)
                KFImageView(imageUrl: imageProfile, size: 46)
                    .clipShape(Circle())
            }

            // Identity
            VStack(alignment: .leading, spacing: 5) {
                Text(languageManager.localizedString(forKey: name))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .fontWeight(.semibold)
                    .foregroundStyle(Color(.label))
                    .lineLimit(1)

                Text(languageManager.localizedString(forKey: role))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                    .fontWeight(.medium)
                    .foregroundStyle(Color(.secondaryLabel))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Color(.tertiarySystemFill),
                        in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                    )
            }

            Spacer(minLength: 6)

            // Status badge
            statusBadge
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private var statusBadge: some View {
        Button {
            if status == .pending { showStatusPopup = true }
        } label: {
            HStack(spacing: 5) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 6, height: 6)
                Text(languageManager.localizedString(forKey: status.rawValue))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .fontWeight(.semibold)
                    .foregroundStyle(statusColor)
                if status == .pending {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .heavy))
                        .foregroundStyle(statusColor.opacity(0.75))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                statusColor.opacity(colorScheme == .dark ? 0.18 : 0.10),
                in: Capsule(style: .continuous)
            )
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(statusColor.opacity(0.28), lineWidth: 0.75)
            }
        }
        .buttonStyle(.plain)
        .allowsHitTesting(status == .pending)
    }

    // MARK: - Section 2: Request

    private var requestSection: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(languageManager.localizedString(forKey: title))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                .fontWeight(.semibold)
                .foregroundStyle(Color(.label))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            if !decs.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(languageManager.localizedString(forKey: decs))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                    .foregroundStyle(Color(.secondaryLabel))
                    .lineLimit(2)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    // MARK: - Section 3: Meta

    private var metaSection: some View {
        HStack(spacing: 0) {
            metaChip(
                icon: "calendar",
                label: startDate.formattedDate()
            )

            Rectangle()
                .fill(Color(.separator))
                .frame(width: 0.5, height: 14)
                .padding(.horizontal, 12)

            metaChip(
                icon: leaveID.isEmpty ? "clock" : "arrow.left.and.right",
                label: languageManager.localizedString(forKey: durationText)
            )

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(statusColor.opacity(colorScheme == .dark ? 0.09 : 0.05))
    }

    @ViewBuilder
    private func metaChip(icon: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(statusColor)
            Text("\(label) day")
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                .foregroundStyle(Color(.secondaryLabel))
                .lineLimit(1)
        }
    }

    // MARK: - Separator Helper

    @ViewBuilder
    private func separatorLine(leadingInset: CGFloat) -> some View {
        Divider()
            .padding(.leading, leadingInset)
    }

    // MARK: - Popover

    private var statusPopover: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(languageManager.localizedString(forKey: "select_status"))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .fontWeight(.bold)
                .foregroundStyle(Color(.label))
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)

            Divider()

            VStack(spacing: 8) {
                popoverRow(
                    icon: "checkmark.circle.fill",
                    iconColor: .prime,
                    labelKey: nextStatuses[0].rawValue,
                    isDisabled: status != .pending,
                    action: handleApproveAction
                )

                popoverRow(
                    icon: "xmark.circle.fill",
                    iconColor: .error,
                    labelKey: nextStatuses[1].rawValue,
                    isDisabled: status != .pending,
                    action: handleRejectAction
                )

                Divider()
                    .padding(.vertical, 2)

                Button { showStatusPopup = false } label: {
                    Text(languageManager.localizedString(forKey: "cancel"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                        .foregroundStyle(Color(.secondaryLabel))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            Color(.tertiarySystemFill),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 16)
        }
        .frame(minWidth: 300)
        .presentationCompactAdaptation(.popover)
    }

    @ViewBuilder
    private func popoverRow(
        icon: String,
        iconColor: Color,
        labelKey: String,
        isDisabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundStyle(iconColor)
                    .frame(width: 30)
                Text(languageManager.localizedString(forKey: labelKey))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                    .foregroundStyle(Color(.label))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(.tertiaryLabel))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(
                iconColor.opacity(0.07),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.35 : 1)
    }

    // MARK: - Actions

    private func handleApproveAction() {
        let next: Status = status == .approved ? .pending : .approved
        let req = AdminPermissionRequest(responseDialog: "")
        if leaveID.isEmpty {
            adminPermissionViewModel.updateStatus(permissionId: permissionID, statusType: next, responseDialog: req)
        } else {
            adminPermissionViewModel.updateStatus(permissionId: leaveID, statusType: next, responseDialog: req)
        }
        status = next
        isChangeStatus = true
        showStatusPopup = false
    }

    private func handleRejectAction() {
        showStatusPopup = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            guard
                let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                let rootViewController = windowScene.windows.first?.rootViewController
            else { return }

            let alertController = UIAlertController(
                title: languageManager.localizedString(forKey: "reject_request"),
                message: languageManager.localizedString(forKey: "please_provide_reason_for_rejection"),
                preferredStyle: .alert
            )
            alertController.addTextField {
                $0.placeholder = languageManager.localizedString(forKey: "enter_reason")
                $0.autocapitalizationType = .sentences
                $0.autocorrectionType = .yes
            }
            alertController.addAction(UIAlertAction(
                title: languageManager.localizedString(forKey: "Cancel"),
                style: .cancel
            ))
            alertController.addAction(UIAlertAction(
                title: languageManager.localizedString(forKey: "Reject"),
                style: .destructive
            ) { _ in
                guard let reason = alertController.textFields?.first?.text,
                      !reason.isEmpty else { return }
                let req = AdminPermissionRequest(responseDialog: reason)
                if leaveID.isEmpty {
                    adminPermissionViewModel.updateStatus(
                        permissionId: permissionID, statusType: .rejected, responseDialog: req)
                } else {
                    adminPermissionViewModel.updateStatus(
                        permissionId: leaveID, statusType: .rejected, responseDialog: req)
                }
                status = .rejected
                isChangeStatus = true
            })
            rootViewController.present(alertController, animated: true)
        }
    }
}

// MARK: - Skeleton

struct CustomAdminRequestCardSkeleton: View {
    @Environment(\.colorScheme) var colorScheme

    private var surface: Color {
        colorScheme == .dark
            ? Color(uiColor: .secondarySystemGroupedBackground)
            : .whi
    }
    private var shimA: Color { Color.gray.opacity(colorScheme == .dark ? 0.28 : 0.22) }
    private var shimB: Color { Color.gray.opacity(colorScheme == .dark ? 0.20 : 0.15) }

    var body: some View {
        VStack(spacing: 0) {
            // Section 1
            HStack(alignment: .center, spacing: 12) {
                Circle().fill(shimA).frame(width: 54, height: 54)
                VStack(alignment: .leading, spacing: 6) {
                    pill(w: 110, h: 14, color: shimA)
                    pill(w: 56,  h: 20, color: shimB, radius: 6)
                }
                Spacer()
                pill(w: 78, h: 30, color: shimA, radius: 15)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)

            Divider().padding(.leading, 76)

            // Section 2
            VStack(alignment: .leading, spacing: 7) {
                pill(w: 160, h: 15, color: shimA)
                pill(w: .infinity, h: 13, color: shimB)
                pill(w: 200,  h: 13, color: shimB)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 13)

            Divider()

            // Section 3
            HStack(spacing: 0) {
                pill(w: 100, h: 13, color: shimB)
                Rectangle().fill(Color(.separator)).frame(width: 0.5, height: 14).padding(.horizontal, 12)
                pill(w: 80,  h: 13, color: shimB)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(Color.gray.opacity(colorScheme == .dark ? 0.09 : 0.04))
        }
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.4 : 0.06), radius: 14, x: 0, y: 6)
        .redacted(reason: .placeholder)
        .shimmering()
    }

    @ViewBuilder
    private func pill(_ w: CGFloat, _ h: CGFloat, _ c: Color, radius: CGFloat = 7) -> some View {
        pill(w: w, h: h, color: c, radius: radius)
    }

    @ViewBuilder
    private func pill(w: CGFloat, h: CGFloat, color: Color, radius: CGFloat = 7) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(color)
            .frame(width: w == .infinity ? nil : w, height: h)
            .frame(maxWidth: w == .infinity ? .infinity : nil)
    }
}

// MARK: - Shimmer

extension View {
    func shimmering() -> some View {
        self.modifier(ShimmerEffect())
    }
}

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .modifier(
                AnimatedMask(phase: phase)
                    .animation(.linear(duration: 1.5).repeatForever(autoreverses: false))
            )
            .onAppear { phase = 0.8 }
    }

    struct AnimatedMask: AnimatableModifier {
        var phase: CGFloat = 0
        var animatableData: CGFloat {
            get { phase }
            set { phase = newValue }
        }
        func body(content: Content) -> some View {
            content.mask(
                LinearGradient(
                    gradient: Gradient(colors: [
                        .black.opacity(0.3), .black, .black.opacity(0.3)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .scaleEffect(3)
                .offset(x: -1 + 2 * phase)
            )
        }
    }
}

// MARK: - Preview

#Preview("Skeleton") {
    ScrollView {
        VStack(spacing: 16) {
            ForEach(0..<4, id: \.self) { _ in
                CustomAdminRequestCardSkeleton()
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
    .environmentObject(LanguageManager.shared)
}
