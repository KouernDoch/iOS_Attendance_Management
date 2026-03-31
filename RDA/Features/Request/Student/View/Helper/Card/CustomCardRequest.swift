//
//  CustomCardRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct CustomRequestCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    var title: String = "Leave Request"
    var desc: String = "Finish Design UI Figma Home Screen page"
    var date: String = "10 Dec 2025"
    var endDate: String? = nil
    var shiftType: ShiftType = .defaultValue
    var time: String = "2-hours"
    @Binding var status: Status
    var isLoadingContent: Bool = false
    var iconUrl: String = "gauge.with.needle"

    // MARK: - Derived

    private var statusColor: Color {
        switch status {
        case .approved: return .prime
        case .rejected: return .error
        case .pending:  return .warning
        }
    }

    private var statusIcon: String {
        switch status {
        case .approved: return "checkmark.circle.fill"
        case .rejected: return "xmark.circle.fill"
        case .pending:  return "clock.fill"
        }
    }

    private var cardIcon: String {
        switch title.lowercased() {
        case let t where t.contains("leave"):    return "ipad.and.arrow.forward"
        case let t where t.contains("overtime"): return "gauge.with.needle"
        default: return iconUrl
        }
    }

    private func formattedDate(from raw: String) -> String {
        let formats = ["yyyy-MM-dd", "dd MMMM yyyy", "dd MMM yyyy"]
        let out = DateFormatter()
        out.dateFormat = "dd MMM yyyy"
        out.locale = Locale(identifier: "en_US_POSIX")
        for fmt in formats {
            let f = DateFormatter()
            f.dateFormat = fmt
            f.locale = Locale(identifier: "en_US_POSIX")
            if let d = f.date(from: raw) { return out.string(from: d) }
        }
        return raw
    }

    private var formattedTime: String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        f.locale = Locale(identifier: "en_US_POSIX")
        if let d = f.date(from: time) {
            let out = DateFormatter()
            out.dateFormat = "HH:mm"
            return out.string(from: d)
        }
        return time
    }

    private var displayTime: String {
        if title.lowercased().contains("leave"), let endDate {
            return formattedLeaveDuration(startedDate: date, endedDate: endDate, shiftType: shiftType)
        }
        return iconUrl == "calendar" ? formattedDate(from: time) : formattedTime
    }

    private func formattedLeaveDuration(startedDate: String, endedDate: String, shiftType: ShiftType) -> String {
        let formats = ["yyyy-MM-dd", "dd-MM-yyyy", "dd MMMM yyyy", "dd MMM yyyy"]
        let locale = Locale(identifier: "en_US_POSIX")
        var start: Date?
        var end: Date?
        for fmt in formats {
            let formatter = DateFormatter()
            formatter.dateFormat = fmt
            formatter.locale = locale
            if start == nil { start = formatter.date(from: startedDate) }
            if end == nil { end = formatter.date(from: endedDate) }
            if start != nil && end != nil { break }
        }

        guard let s = start, let e = end else { return time }

        let startDate = min(s, e)
        let endDate = max(s, e)
        let totalDays = Double((Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0) + 1)

        var duration = totalDays
        if shiftType == .morning || shiftType == .afternoon {
            duration -= 0.5
        }

        if duration <= 0 { return "0 day" }
        if duration.truncatingRemainder(dividingBy: 1) == 0 {
            let value = Int(duration)
            return value == 1 ? "1 day" : "\(value) days"
        }
        return "\(duration) day"
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: 0) {

            // Left accent strip
            LinearGradient(
                colors: [statusColor, statusColor.opacity(0.65)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 4)
            .clipShape(.rect(topLeadingRadius: 16, bottomLeadingRadius: 16))

            // Card content
            HStack(alignment: .center, spacing: 14) {

                // Icon badge
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [statusColor.opacity(0.18), statusColor.opacity(0.07)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    Image(systemName: cardIcon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(statusColor)
                }

                // Text block
                VStack(alignment: .leading, spacing: 5) {

                    // Title row + status pill
                    HStack(alignment: .center, spacing: 8) {
                        Text(languageManager.localizedString(forKey: title))
                            .font(.custom(languageManager.getFont(), size: 16))
                            .fontWeight(.semibold)
                            .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                            .lineLimit(1)

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: statusIcon)
                                .font(.system(size: 10, weight: .bold))
                            Text(languageManager.localizedString(forKey: status.rawValue))
                                .font(.custom(languageManager.getFont(), size: 11))
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(statusColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(statusColor.opacity(0.12)))
                        .overlay(Capsule().stroke(statusColor.opacity(0.28), lineWidth: 1))
                    }

                    // Description (user content — not run through localizer)
                    Text(desc.isEmpty ? "—" : desc)
                        .font(.custom(languageManager.getFont(), size: 14))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    // Meta row
                    HStack(spacing: 16) {
                        Label(formattedDate(from: date), systemImage: "calendar")
                        Label(displayTime, systemImage: iconUrl)
                    }
                    .font(.custom(languageManager.getFont(), size: 12))
                    .foregroundStyle(Color.secondary.opacity(0.75))
                    .labelStyle(MetaLabelStyle())
                    .padding(.top, 1)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color(white: 0.12) : Color.white)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: statusColor.opacity(colorScheme == .dark ? 0.14 : 0.09), radius: 8, x: 0, y: 3)
        .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.04), radius: 2, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    colorScheme == .dark
                        ? statusColor.opacity(0.18)
                        : Color.gray.opacity(0.08),
                    lineWidth: 1
                )
        )
        .padding(.vertical, 2)
    }
}

// MARK: - Meta label style

private struct MetaLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.secon)
            configuration.title
        }
    }
}

// MARK: - Skeleton

struct CustomRequestCardSkeleton: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 0) {

            SkeletonView(shape: RoundedRectangle(cornerRadius: 0))
                .frame(width: 4)
                .clipShape(.rect(topLeadingRadius: 16, bottomLeadingRadius: 16))

            HStack(alignment: .center, spacing: 14) {

                SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                    .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 130, height: 13)
                        Spacer()
                        SkeletonView(shape: Capsule())
                            .frame(width: 68, height: 20)
                    }

                    SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                        .frame(height: 11)

                    HStack(spacing: 16) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 90, height: 10)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 70, height: 10)
                    }
                    .padding(.top, 1)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark ? Color(white: 0.12) : Color.white)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.07), lineWidth: 1)
        )
        .padding(.vertical, 2)
    }
}

#Preview {
    VStack(spacing: 10) {
        CustomRequestCardSkeleton()
        CustomRequestCardSkeleton()
    }
    .padding()
    .environmentObject(LanguageManager.shared)
}
