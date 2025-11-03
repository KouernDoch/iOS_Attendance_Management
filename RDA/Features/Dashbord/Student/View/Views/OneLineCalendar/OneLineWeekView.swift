

import SwiftUI

import SwiftUI

struct OneLineWeekView: View {
    @EnvironmentObject var languageManager: LanguageManager
    var calendar: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }()
    
    var locale: Locale = .current
    var geo: GeometryProxy
    
    var body: some View {
        VStack(alignment: .center) {
            TimelineView(.periodic(from: calendar.startOfDay(for: Date()), by: 24 * 60 * 60)) { _ in
                let today = Date()
                let weekDates = generateWeekDates(for: today)
                
                HStack(spacing: geo.size.width * 0.036) {
                    ForEach(Weekday.allCases, id: \.self) { weekday in
                        if let date = weekDates[weekday] {
                            WeekdayCellView(
                                calendar: calendar,
                                weekday: weekday,
                                date: date,
                                geo: geo
                            )
                            .environmentObject(languageManager)
                        }
                    }
                }
            }
        }
    }
}

struct WeekdayCellView: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    @Environment(\.colorScheme) var colorScheme
    var calendar: Calendar
    var weekday: Weekday
    var date: Date
    var geo: GeometryProxy
    
    var body: some View {
        let today = Date()
        let isToday = calendar.isDate(date, inSameDayAs: today)
        let isWeekend = weekday.isWeekend
        let weekendBgColor = Color(red: 0.976, green: 0.388, blue: 0.388).opacity(0.4)
        let weekdayActiveColor = Color(red: 0.220, green: 0.420, blue: 0.965)
        
        VStack {
            Text("\(calendar.component(.day, from: date))")
            Text(languageManager.localizedString(forKey: weekday.shortName.lowercased()))
        }
        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
        .foregroundStyle(isToday ? Color.white : (colorScheme == .dark ? .white : .black))
        .frame(
            width: geo.size.width * 0.1,
            height: geo.size.width * 0.14
        )
        .background(
            isToday
            ? (isWeekend ? Color.error : weekdayActiveColor)
            : (isWeekend ? weekendBgColor : Color.whi)
        )
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 5, y: 5)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

private extension OneLineWeekView {
    func generateWeekDates(for date: Date) -> [Weekday: Date] {
        var result: [Weekday: Date] = [:]
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: date)?.start else {
            return result
        }
        
        for (index, weekday) in Weekday.allCases.enumerated() {
            if let date = calendar.date(byAdding: .day, value: index, to: startOfWeek) {
                result[weekday] = date
            }
        }
        return result
    }
}
#Preview{
    ContentView()
        .environmentObject(LanguageManager.shared)
}
