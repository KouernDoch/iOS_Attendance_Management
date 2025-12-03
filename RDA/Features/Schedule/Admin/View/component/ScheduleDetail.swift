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
    var body: some View {
        GeometryReader { geometry in
            ZStack{
                Color.background.ignoresSafeArea()
                ScrollView(.vertical, showsIndicators: false){
                    VStack(spacing: 20) {
                        VStack(spacing: 18) {
                            VStack(alignment:.leading, spacing: 20){
                                HStack{
                                    Text(languageManager.localizedString(forKey: requestDetailType))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(colorScheme == .light ? Color.black : Color.white)
                                    Spacer()
                                    Button(action: {
                                        
                                    }) {
                                        Text(languageManager.localizedString(forKey: status.rawValue))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                                            .foregroundStyle(color)
                                            .bold()
                                            .padding(5)
                                            .padding(.horizontal, 3)
                                            .overlay {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(color.opacity(0.1))
                                                    .stroke(Color(color), lineWidth: 1)
                                            }
                                    }

                                }
                                Divider()
                                
                                DateView(label: "Date", selectedDate: schedule.dutyDate.formattedDate())
                                
                                HStack{
                                    DateView(label: "Start from", selectedDate: schedule.startTime, iconUrl: "clock.arrow.circlepath")
                                    DateView(label: "End at", selectedDate: schedule.endTime, iconUrl: "clock.arrow.circlepath")
                                }
                                HStack{
                                    DurationLabel(
                                        duration: calculateDuration(start: schedule.startTime, end: schedule.endTime),
                                        isViewOnly: true)
                                    DurationLabel(
                                        duration: schedule.isWeekday ? "Week Day" : "Weekend",
                                        isViewOnly: true,
                                        labelName: "type",
                                        iconUrl: "circle.grid.2x2"
                                    )

                                }
                            }
                            .padding()
                            .padding(.top, 20)
                            .background(
                                (colorScheme == .light ? Color.gray.opacity(0.03) : Color.white.opacity(0.05))
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(
                                        (colorScheme == .light ? Color.clear : Color.gray.opacity(0.6)),
                                        lineWidth: 1
                                    )
                            }
                            .cornerRadius(15)
                            
                            VStack(alignment: .leading, spacing: 15) {
                                Text(languageManager.localizedString(forKey: "instructors"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .foregroundStyle(colorScheme == .light ? Color.black : Color.white)
                                    .padding(.horizontal)
                                
                                if scheduleViewModel.isLoading {
                                    VStack(spacing : 12) {
                                        ForEach(1...2, id: \.self) { _ in
                                            InstructorCardSkeleton()
                                        }
                                    }
                                    .padding()
                                    .overlay {
                                        SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                                    }
                                    .cornerRadius(15)
                                } else {
                                    VStack(spacing: 12) {
                                        ForEach(schedule.instructor, id: \.userID) { instructor in
                                            InstructorCard(instructor: instructor)
                                        }
                                    }
                                    .padding()
                                    .background(
                                        (colorScheme == .light ? Color.gray.opacity(0.03) : Color.white.opacity(0.05))
                                    )
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(
                                                (colorScheme == .light ? Color.clear : Color.gray.opacity(0.6)),
                                                lineWidth: 1
                                            )
                                    }
                                    .cornerRadius(15)
                                }
                            }
                            
                            if scheduleViewModel.isLoading || !schedule.studentsWithOvertime.isEmpty {
                                VStack(alignment: .leading, spacing: 15) {
                                    HStack {
                                        Text(languageManager.localizedString(forKey: "students_with_overtime"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                            .foregroundStyle(colorScheme == .light ? Color.black : Color.white)
                                            .padding(.horizontal)
                                        Spacer()
                                        
                                        if !scheduleViewModel.isLoading {
                                            Image(systemName: "person.3")
                                                .font(Font.system(size: 13))
                                                .foregroundColor(colorScheme == .light ? Color.black : Color.white)
                                            Text("\(schedule.totalStudentOvertimes) \(schedule.totalStudentOvertimes == 1 ? "student" : "students")")
                                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                                    .foregroundStyle(colorScheme == .dark ? .white : .black)
                                        }
                                    }
                                    
                                    if scheduleViewModel.isLoading {
                                        VStack(spacing: 12) {
                                            ForEach(1...3, id: \.self) { _ in
                                                StudentOvertimeCardSkeleton()
                                            }
                                        }
                                        .padding()
                                        .overlay {
                                            SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                                        }
                                        .cornerRadius(15)
                                    } else {
                                        VStack(spacing: 12) {
                                            ForEach(schedule.studentsWithOvertime, id: \.overtimeID) { student in
                                                StudentOvertimeCard(student: student)
                                            }
                                        }
                                        .padding()
                                        .background(
                                            (colorScheme == .light ? Color.gray.opacity(0.03) : Color.white.opacity(0.05))
                                        )
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 15)
                                                .stroke(
                                                    (colorScheme == .light ? Color.clear : Color.gray.opacity(0.6)),
                                                    lineWidth: 1
                                                )
                                        }
                                        .cornerRadius(15)
                                    }
                                }
                            }
                            
                        }
                        .padding()
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .navigationBarBackButtonHidden(true)
                    .toolbarBackground(.clear, for: .navigationBar)
                    .shadow(radius: 0.2)
                    .background(Color.background)
                    .toolbarBackground(.visible, for: .navigationBar)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: {
                                dismiss()
                            }) {
                                Image(systemName: "chevron.backward")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(colorScheme == .light ? Color.black : Color.white)
                                    .padding(8)
                                    .background(Color.clear)
                            }
                        }
                        
                        ToolbarItem(placement: .principal) {
                            Text(languageManager.localizedString(forKey: "schedule_detail"))
                                .font(.headline)
                                .foregroundStyle(colorScheme == .light ? .black : .white)
                        }
                    }
                }
            }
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
