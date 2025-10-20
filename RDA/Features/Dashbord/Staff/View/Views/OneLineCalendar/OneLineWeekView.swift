

import SwiftUI

enum Weekday: Int, CaseIterable {
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7
    case sunday = 1
    
    var shortName: String {
        switch self {
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        case .sunday: return "Sun"
        }
    }
    
    var isWeekend: Bool {
        self == .saturday || self == .sunday
    }
}

struct OneLineWeekView: View {
    var calendar: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // 1 = Sunday, 2 = Monday
        return calendar
    }()
    
    var locale: Locale = .current
    var geo: GeometryProxy
    
    var body: some View {
        VStack(alignment: .center) {
            TimelineView(.periodic(from: calendar.startOfDay(for: Date()), by: 24 * 60 * 60)) { _ in
                let today = Date()
                let weekDates = generateWeekDates(for: today)
                
                HStack(spacing: geo.size.width * 0.024) {
                    ForEach(Weekday.allCases, id: \.self) { weekday in
                        if let date = weekDates[weekday] {
                            let isToday = calendar.isDate(date, inSameDayAs: today)
                            let isWeekend = weekday.isWeekend
                            
                            let weekendBgColor = Color(red: 0.976, green: 0.388, blue: 0.388).opacity(0.4)
                            let weekdayActiveColor = Color(red: 0.220, green: 0.420, blue: 0.965)
                            
                            VStack {
                                Text("\(calendar.component(.day, from: date))")
                                Text(weekday.shortName)
                                    .font(.caption)
                            }
                            .font(.subheadline.weight(isToday ? .semibold : .regular))
                            .foregroundStyle(isToday ? Color.white : .black)
                            .frame(
                                width: geo.size.width * 0.11,
                                height: geo.size.width * 0.15
                            )
                            .background(
                                isToday
                                ? (isWeekend ? Color.red : weekdayActiveColor)
                                : (isWeekend ? weekendBgColor : Color.white)
                            )
                            .cornerRadius(10)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 5, y: 5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
    }
}

private extension OneLineWeekView {
    /// Generate mapping of Weekday -> Date for the current week
    func generateWeekDates(for date: Date) -> [Weekday: Date] {
        var result: [Weekday: Date] = [:]
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: date)?.start else {
            return result
        }
        
        // Loop enum instead of raw 0..<7
        for (index, weekday) in Weekday.allCases.enumerated() {
            if let date = calendar.date(byAdding: .day, value: index, to: startOfWeek) {
                result[weekday] = date
            }
        }
        return result
    }
}


#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}
