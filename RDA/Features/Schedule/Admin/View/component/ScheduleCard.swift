import SwiftUI

struct ScheduleCard: View {
    @EnvironmentObject var languageManager : LanguageManager
    
    @Environment(\.colorScheme) var colorScheme
    
    let instructorName: String?
    let shift: Shift?
    let startTime: String?
    let endTime: String?
    let weekdayType: DayType?
    let duration: String?
    let status: ScheduleStatus?
            
    func statusColor(status: ScheduleStatus) -> Color {
        if status.rawValue == "Padding" {
            return .warning
        }else if (status.rawValue == "Completed"){
            return .success
        }else {
            return colorScheme == .dark ? .white : .black
        }
    }
    
    private func parseTimeToMinutes(_ timeString: String) -> Int? {
        let trimmed = timeString.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let withoutPeriod = trimmed.replacingOccurrences(of: "am", with: "").replacingOccurrences(of: "pm", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        let components = withoutPeriod.split(separator: ":")
        guard components.count == 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]) else {
            return nil
        }
        
        var hour24 = hour
        if trimmed.contains("pm") && hour != 12 {
            hour24 = hour + 12
        } else if trimmed.contains("am") && hour == 12 {
            hour24 = 0
        }
        
        return hour24 * 60 + minute
    }
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(statusColor(status: status ?? .Padding ))
                    .frame(width: 5)
                    .cornerRadius(3)
                    .padding()

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "name"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.035))
                                        .foregroundColor(.blac)
                                    Text(instructorName ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "start_from"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.035))
                                        .foregroundColor(.blac)
                                    Text(startTime ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "shift"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.035))
                                        .foregroundColor(.blac)
                                    Text(shift?.rawValue ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "end_at"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.035))
                                        .foregroundColor(.blac)
                                    Text(endTime ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "type"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.035))
                                        .foregroundColor(.blac)
                                    Text(weekdayType?.rawValue ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    let durationText: String = {
                                        guard let startTime = startTime, let endTime = endTime,
                                              startTime != "--", endTime != "--",
                                              !startTime.isEmpty, !endTime.isEmpty else {
                                            return "--"
                                        }
                                        
                                        guard let startMinutes = parseTimeToMinutes(startTime),
                                              let endMinutes = parseTimeToMinutes(endTime) else {
                                            return "--"
                                        }
                                        
                                        guard startMinutes >= 0, startMinutes < 24 * 60,
                                              endMinutes >= 0, endMinutes < 24 * 60 else {
                                            return "--"
                                        }
                                        
                                        var durationMinutes = endMinutes - startMinutes
                                        
                                        if durationMinutes < 0 {
                                            durationMinutes += 24 * 60
                                        }
                                        
                                        guard durationMinutes >= 0, durationMinutes <= 24 * 60 else {
                                            return "--"
                                        }
                                        
                                        let hours = durationMinutes / 60
                                        let minutes = durationMinutes % 60
                                        
                                        if hours == 0 {
                                            return minutes > 0 ? "\(minutes)mn" : "0 hour"
                                        } else if hours == 1 {
                                            return "\(hours) hours \(minutes > 0 ? "\(minutes)mn" : "")".trimmingCharacters(in: .whitespaces)
                                        } else {
                                            return "\(hours) hours \(minutes > 0 ? "\(minutes)mn" : "")".trimmingCharacters(in: .whitespaces)
                                        }
                                    }()
                                    
                                    Text(languageManager.localizedString(forKey: "duration"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.035))
                                        .foregroundColor(.blac)
                                    Text(durationText)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
            }
            .background(
                (colorScheme == .light ? Color.white : Color.white.opacity(0.05))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        (colorScheme == .light ? Color.clear : Color.gray.opacity(0.5)),
                        lineWidth: 1
                    )
            }
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .frame(height: 120)
    }
}
#Preview{
    ScheduleView()
        .environmentObject(LanguageManager.shared)
}
