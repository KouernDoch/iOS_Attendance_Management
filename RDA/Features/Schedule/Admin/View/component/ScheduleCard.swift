import SwiftUI

struct ScheduleCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    let instructors: [StandByInstructor]
    let dutyDate: String?
    let isWeekday: Bool
    let startTime: String?
    let endTime: String?
    let status: ScheduleStatus?

    private var statusLabel: String {
        switch status ?? .Padding {
        case .Approved: return "Approved"
        case .Rejected: return "Rejected"
        case .Padding:  return "Pending"
        }
    }

    private var statusTagColor: Color {
        switch status ?? .Padding {
        case .Approved: return .prime
        case .Rejected: return .error
        case .Padding:  return .warning
        }
    }

    private var dayTypeLabel: String {
        isWeekday ? "Weekday" : "Weekend"
    }

    private var formattedDutyDate: String {
        guard let raw = dutyDate, !raw.isEmpty else { return "--" }

        let out = DateFormatter()
        out.dateFormat = "MMM dd, yyyy"
        out.locale = Locale(identifier: "en_US_POSIX")

        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: raw) { return out.string(from: date) }
        iso.formatOptions = [.withInternetDateTime]
        if let date = iso.date(from: raw) { return out.string(from: date) }
        iso.formatOptions = [.withFullDate]
        if let date = iso.date(from: raw) { return out.string(from: date) }

        let inputFormats = ["yyyy-MM-dd", "yyyy-MM-dd HH:mm:ss", "dd MMM yyyy", "dd MMMM yyyy"]
        for format in inputFormats {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            formatter.locale = Locale(identifier: "en_US_POSIX")
            if let date = formatter.date(from: raw) {
                return out.string(from: date)
            }
        }

        return raw
    }

    private var displayStartTime: String {
        guard let startTime, !startTime.isEmpty else { return "--" }
        return formatTimeTo12Hour(startTime)
    }

    private var displayEndTime: String {
        guard let endTime, !endTime.isEmpty else { return "--" }
        return formatTimeTo12Hour(endTime)
    }

    private var durationHoursText: String {
        guard let startTime,
              let endTime,
              let startMinutes = parseTimeToMinutes(startTime),
              let endMinutes = parseTimeToMinutes(endTime) else {
            return "--"
        }

        let normalizedEnd = endMinutes < startMinutes ? endMinutes + (24 * 60) : endMinutes
        let duration = Double(normalizedEnd - startMinutes) / 60.0
        return String(format: "%.1f hours", duration)
    }

    private var instructorList: [StandByInstructor] {
        instructors.filter { !$0.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private var avatarRingColor: Color {
        colorScheme == .dark
            ? Color(white: 0.11)
            : Color(UIColor.secondarySystemGroupedBackground)
    }

    private func parseTimeToMinutes(_ timeString: String) -> Int? {
        let trimmed = timeString.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let stripped = trimmed
            .replacingOccurrences(of: "am", with: "")
            .replacingOccurrences(of: "pm", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = stripped.split(separator: ":")
        guard parts.count == 2,
              let hour = Int(parts[0]),
              let min  = Int(parts[1]) else { return nil }
        var h = hour
        if trimmed.contains("pm") && hour != 12 { h = hour + 12 }
        else if trimmed.contains("am") && hour == 12 { h = 0 }
        return h * 60 + min
    }

    private func formatTimeTo12Hour(_ timeString: String) -> String {
        let trimmed = timeString.trimmingCharacters(in: .whitespacesAndNewlines)

        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        let output = DateFormatter()
        output.locale = Locale(identifier: "en_US_POSIX")
        output.dateFormat = "h:mm a"

        let inputFormats = ["HH:mm:ss", "HH:mm", "h:mm a", "hh:mm a"]
        for format in inputFormats {
            parser.dateFormat = format
            if let date = parser.date(from: trimmed) {
                return output.string(from: date)
            }
        }

        return timeString
    }

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(dayTypeLabel)
                    .font(.custom(languageManager.getFont(), size: 11))
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.14), in: Capsule())

                Text(statusLabel)
                    .font(.custom(languageManager.getFont(), size: 11))
                    .fontWeight(.semibold)
                    .foregroundStyle(statusTagColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(statusTagColor.opacity(0.14), in: Capsule())

                Spacer()

                Text(formattedDutyDate)
                    .font(.custom(languageManager.getFont(), size: 12))
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(displayStartTime)
                        .font(.custom(languageManager.getFont(), size: 18))
                        .fontWeight(.bold)
                        .foregroundStyle(colorScheme == .dark ? .white : Color(.label))

                    Text("until \(displayEndTime)")
                        .font(.custom(languageManager.getFont(), size: 13))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(durationHoursText)
                    .font(.custom(languageManager.getFont(), size: 16))
                    .fontWeight(.bold)
                    .foregroundStyle(.green)
                    .multilineTextAlignment(.trailing)
            }

            Divider().opacity(0.32)

            HStack(alignment: .center, spacing: 10) {
                overlappingInstructorAvatars
                instructorNamesText
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(colorScheme == .dark
                      ? Color(white: 0.11)
                      : Color(UIColor.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(colorScheme == .dark ? 0.08 : 0.05), lineWidth: 1)
        )
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0 : 0.06),
            radius: 10, x: 0, y: 4
        )
    }

    // MARK: - Instructors (overlapping avatars + names)

    @ViewBuilder
    private var overlappingInstructorAvatars: some View {
        let list = instructorList
        let size: CGFloat = 34
        let overlap: CGFloat = -10

        if list.isEmpty {
            Circle()
                .fill(statusTagColor.opacity(0.14))
                .frame(width: size, height: size)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(statusTagColor)
                )
                .overlay(Circle().stroke(avatarRingColor, lineWidth: 2))
        } else {
            let visible = Array(list.prefix(2))
            let overflow = list.count - visible.count

            HStack(spacing: overlap) {
                ForEach(Array(visible.enumerated()), id: \.offset) { index, inst in
                    KFImageView(imageUrl: inst.userInfo.imageURL ?? "", size: size)
                        .overlay(
                            Circle()
                                .stroke(avatarRingColor, lineWidth: 2)
                        )
                        .zIndex(Double(visible.count - index))
                }
                if overflow > 0 {
                    Text("+\(overflow)")
                        .font(.custom(languageManager.getFont(), size: 11))
                        .fontWeight(.bold)
                        .foregroundStyle(.secondary)
                        .frame(width: size, height: size)
                        .background(
                            Circle()
                                .fill(colorScheme == .dark
                                      ? Color(white: 0.2)
                                      : Color(UIColor.tertiarySystemFill))
                        )
                        .overlay(Circle().stroke(avatarRingColor, lineWidth: 2))
                }
            }
        }
    }

    @ViewBuilder
    private var instructorNamesText: some View {
        let list = instructorList
        if list.isEmpty {
            Text("Unknown")
                .font(.custom(languageManager.getFont(), size: 14))
                .fontWeight(.bold)
                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                .lineLimit(1)
        } else {
            Text(instructorDisplayNames)
                .font(.custom(languageManager.getFont(), size: 14))
                .fontWeight(.semibold)
                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                .lineLimit(2)
                .minimumScaleFactor(0.9)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var instructorDisplayNames: String {
        let names = instructorList.map(\.fullName)
        if names.count >= 2 {
            return "\(names[0]) & \(names[1])"
        }
        return names.first ?? "Unknown"
    }
}

#Preview {
    ScheduleView()
        .environmentObject(LanguageManager.shared)
}
