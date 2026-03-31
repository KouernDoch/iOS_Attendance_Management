//
//  ScheduleDetail.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct ScheduleDetailView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "schedule_information"
    var role: UserRoles
    var schedule: ScheduleItem
    var scheduleViewModel: ScheduleViewModel
    @Environment(\.colorScheme) var colorScheme: ColorScheme

    private struct MemberSheetItem: Identifiable {
        let id: String
        let member: StudentsWithOT
    }

    @State private var selectedMemberSheetItem: MemberSheetItem?
    
    var status: Status {
        switch schedule.status.uppercased() {
        case "APPROVED":
            return .approved
        case "REJECTED":
            return .rejected
        default:
            return .pending
        }
    }
    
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

    private var typeText: String {
        schedule.isWeekday ? "Week Day" : "Weekend"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                detailCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            sectionHeader(title: requestDetailType, icon: "calendar.badge.clock")
                            Spacer()
                            Text(languageManager.localizedString(forKey: status.rawValue))
                                .font(.custom(languageManager.getFont(), size: 12))
                                .fontWeight(.semibold)
                                .foregroundStyle(color)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(color.opacity(0.14)))
                        }

                        instructorStandbySection()
                        Divider()

                        HStack(spacing: 10) {
                            infoTile(
                                label: "Date",
                                value: schedule.dutyDate.formattedDate(),
                                icon: "calendar",
                                color: color
                            )
                            infoTile(
                                label: "type",
                                value: typeText,
                                icon: "circle.grid.2x2.fill",
                                color: color
                            )
                        }

                        HStack(spacing: 10) {
                            infoTile(
                                label: "Start from",
                                value: "\(schedule.startTime) hour",
                                icon: "clock",
                                color: .secon
                            )
                            infoTile(
                                label: "End at",
                                value: "\(schedule.endTime) hour",
                                icon: "clock.fill",
                                color: .secon
                            )
                        }

                        infoTile(
                            label: "duration",
                            value: calculateDuration(start: schedule.startTime, end: schedule.endTime),
                            icon: "hourglass",
                            color: .secon
                        )
                    }
                }

                detailCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            sectionHeader(title: "member_join_overtime", icon: "person.2.fill")
                            Spacer()
                            if !scheduleViewModel.isLoading {
                                Text("\(schedule.totalStudentOvertimes)")
                                    .font(.custom(languageManager.getFont(), size: 12))
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(color))
                            }
                        }

                        if scheduleViewModel.isLoading {
                            VStack(spacing: 12) {
                                ForEach(1...3, id: \.self) { _ in
                                    StudentOvertimeCardSkeleton()
                                }
                            }
                            .overlay {
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                            }
                        } else if schedule.studentsWithOvertime.isEmpty {
                            Text(languageManager.localizedString(forKey: "No members"))
                                .font(.custom(languageManager.getFont(), size: 14))
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 10)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(schedule.studentsWithOvertime.enumerated()), id: \.element.overtimeID) { index, student in
                                    memberRow(student)
                                    if index < schedule.studentsWithOvertime.count - 1 {
                                        Divider().padding(.leading, 56)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .background(Color(colorScheme == .light ? UIColor.systemGroupedBackground : UIColor.systemBackground))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(colorScheme == .light ? Color.black : Color.white)
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text(languageManager.localizedString(forKey: "schedule_detail"))
                    .font(.custom(languageManager.getFont(), size: 16))
                    .fontWeight(.semibold)
                    .foregroundStyle(colorScheme == .light ? .black : .white)
            }
        }
        .sheet(item: $selectedMemberSheetItem) { item in
            memberInfoSheet(member: item.member)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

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
    }

    @ViewBuilder
    private func instructorStandbySection() -> some View {
        let instructors = schedule.instructor.filter {
            !$0.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }

        VStack(alignment: .leading, spacing: 10) {
            if scheduleViewModel.isLoading {
                VStack(spacing: 12) {
                    ForEach(1...2, id: \.self) { _ in
                        InstructorCardSkeleton()
                    }
                }
                .overlay {
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                }
            } else if instructors.isEmpty {
                Text("No instructor")
                    .font(.custom(languageManager.getFont(), size: 14))
                    .foregroundStyle(.secondary)
            } else {
                if instructors.count > 1 {
                    let visible = Array(instructors.prefix(4))
                    let overflow = instructors.count - visible.count
                    let avatarSize: CGFloat = 40
                    let ringColor: Color = colorScheme == .dark
                        ? Color(white: 0.11)
                        : Color(UIColor.secondarySystemGroupedBackground)

                    HStack(alignment: .center, spacing: 12) {
                        HStack(spacing: -12) {
                            ForEach(Array(visible.enumerated()), id: \.offset) { index, instructor in
                                KFImageView(imageUrl: instructor.userInfo.imageURL ?? "", size: avatarSize)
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

                        VStack(alignment: .leading, spacing: 2) {
                            Text(instructors.map(\.fullName).joined(separator: ", "))
                                .font(.custom(languageManager.getFont(), size: 14))
                                .fontWeight(.semibold)
                                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                                .minimumScaleFactor(0.88)
                            Text(languageManager.localizedString(forKey: "Instructor Standby"))
                                .font(.custom(languageManager.getFont(), size: 12))
                                .foregroundStyle(.secondary)
                        }
//                        Spacer(minLength: 0)
                    }
                    .padding(10)
                } else if let instructor = instructors.first {
                    HStack(spacing: 12) {
                        KFImageView(imageUrl: instructor.userInfo.imageURL ?? "", size: 42)
                            .overlay(Circle().stroke(color.opacity(0.25), lineWidth: 1.5))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(instructor.fullName)
                                .font(.custom(languageManager.getFont(), size: 14))
                                .fontWeight(.semibold)
                                .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                            Text(languageManager.localizedString(forKey: "Instructor Standby"))
                                .font(.custom(languageManager.getFont(), size: 12))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(10)
                }
            }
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
    private func memberRow(_ student: StudentsWithOT) -> some View {
        Button {
            selectedMemberSheetItem = MemberSheetItem(id: student.overtimeID, member: student)
        } label: {
            HStack(spacing: 12) {
                KFImageView(imageUrl: student.currentUser.userInfo.imageURL ?? "", size: 42)
                    .overlay(Circle().stroke(color.opacity(0.25), lineWidth: 1.5))

                VStack(alignment: .leading, spacing: 3) {
                    Text(student.currentUser.fullName)
                        .font(.custom(languageManager.getFont(), size: 14))
                        .fontWeight(.semibold)
                        .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                        .lineLimit(1)

                    Text(student.objective.isEmpty ? student.currentUser.email : student.objective)
                        .font(.custom(languageManager.getFont(), size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Text(student.duration.formattedOnlyHourly())
                    .font(.custom(languageManager.getFont(), size: 11))
                    .fontWeight(.semibold)
                    .foregroundStyle(color)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(color.opacity(0.12)))

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .padding(.vertical, 10)
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func memberInfoSheet(member: StudentsWithOT) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                detailCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 12) {
                            KFImageView(imageUrl: member.currentUser.userInfo.imageURL ?? "", size: 52)
                                .overlay(Circle().stroke(color.opacity(0.3), lineWidth: 1.5))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(member.currentUser.fullName)
                                    .font(.custom(languageManager.getFont(), size: 16))
                                    .fontWeight(.bold)
                                    .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                                    .lineLimit(1)

                                Text(member.currentUser.userInfo.username ?? member.currentUser.email)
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

                        HStack(spacing: 10) {
                            infoTile(
                                label: "Date",
                                value: schedule.dutyDate.formattedDate(),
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
