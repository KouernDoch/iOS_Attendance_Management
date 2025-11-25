import SwiftUI
import Kingfisher

struct NotificationCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    var description: String
    var userName: String
    var userProfile: String
    var timeStemp: String
    var isRead: Bool
    
    func timeAgo(from dateString: String) -> String {
        let dateFormater = DateFormatter()
        dateFormater.dateFormat = "EEEE, dd MMMM yyyy HH:mm:ss"
        dateFormater.locale = Locale(identifier: "en_US_POSIX")
        
        guard let date = dateFormater.date(from: dateString) else {
            return "wrong format data input"
        }
        
        let now = Date()
        let second = Int(now.timeIntervalSince(date))
        
        if second < 60 {
            return "\(second) \(languageManager.localizedString(forKey: "seconds_ago"))"
        }
        let minute = second / 60
        if minute < 60 {
            return "\(minute) \(languageManager.localizedString(forKey: "minutes_ago"))"
        }
        let hour = minute / 60
        if hour < 24 {
            return "\(hour) \(languageManager.localizedString(forKey: "hours_ago"))"
        }
        let day = hour / 24
        if day < 7 {
            return "\(day) \(languageManager.localizedString(forKey: "days_ago"))"
        }
        let week = day / 7
        return "\(week) \(languageManager.localizedString(forKey: "weeks_ago"))"
    }
    
var body: some View {
        HStack{
            HStack{
                KFImageView(imageUrl: userProfile)
            }
            VStack(alignment: .leading){
                HStack{
                    Text(userName)
                        .font(.custom(languageManager.getFont(), size: 14))
                        .fontWeight(.semibold)
                        .foregroundStyle(colorScheme == .dark ? .white : .black)
                    Spacer()
                    Text("\(timeAgo(from: timeStemp))")
                        .font(.custom(languageManager.getFont(), size: 12))
                        .foregroundStyle(.gra)
                }  
                Text(description)
                    .lineLimit(2)
                    .font(.custom(languageManager.getFont(), size: 12))
                    .foregroundStyle(.gra)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding()
        .background(isRead ? .background : .secon.opacity(0.1))
        .cornerRadius(8)
    }
}

extension View {
    func shimmer() -> some View {
        self
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0),
                        Color.white.opacity(0.4),
                        Color.white.opacity(0)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .rotationEffect(.degrees(30))
                .offset(x: -200)
                .animation(Animation.linear(duration: 1.2).repeatForever(autoreverses: false),
                           value: UUID())
            )
    }
}

