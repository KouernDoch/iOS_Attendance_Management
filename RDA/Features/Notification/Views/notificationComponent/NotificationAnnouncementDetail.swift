//
//  NotificationAnnouncementDetail.swift
//  RDA
//
//  Created by MacBook on 12/02/25.
//
import SwiftUI
import Kingfisher

struct NotificationAnnouncementDetail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    var notification: StudentNotificationModel
    
    func timeAgo(from dateString: String) -> String {
        let dateFormater = DateFormatter()
        dateFormater.dateFormat = "EEEE, dd MMMM yyyy HH:mm:ss"
        dateFormater.locale = Locale(identifier: "en_US_POSIX")
        
        guard let date = dateFormater.date(from: dateString) else {
            return dateString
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
        NavigationStack {
            GeometryReader { geometry in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Sender Profile Section
                        VStack(spacing: 18) {
                            HStack {
                                KFImageView(
                                    imageUrl: notification.sender.imageURL ?? "",
                                    size: geometry.size.width * 0.15,
                                    cornerRadius: geometry.size.width
                                )
                                
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(notification.sender.userName)
                                        .font(.custom(languageManager.getFont(), size: 18))
                                        .fontWeight(.semibold)
                                    
                                    Text(timeAgo(from: notification.createdAt))
                                        .font(.custom(languageManager.getFont(), size: 14))
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            }
                            .padding()
                            .cornerRadius(15)
                            
                            HStack{
                                Spacer()
                                Image(systemName: "bell")
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                    .foregroundStyle(.prime)
                                Text("Special Announcement")
                                    .font(.custom(languageManager.getFont(), size: 18))
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.prime)
                                Spacer()
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.prime.opacity(0.3))
                            .cornerRadius(15)
                            
                            // Announcement Message Section
                            VStack(alignment: .leading) {
                                Text(languageManager.localizedString(forKey: "Message"))
                                    .font(.custom(languageManager.getFont(), size: 16))
                                    .foregroundStyle(.gra)
                                    .fontWeight(.semibold)
                                    .padding(.bottom, 5)
                                Text(notification.message)
                                    .font(.custom(languageManager.getFont(), size: 16))
                                    .foregroundStyle(colorScheme == .dark ? .white : .black)
                                    .lineSpacing(4)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(.whi)
                            .cornerRadius(15)
                        }
                        .padding()
                    }
                }
                .background(colorScheme == .light ? Color.background : Color.clear)
                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .principal) {
//                        Text(languageManager.localizedString(forKey: "Announcement"))
//                            .bold()
//                    }
//                }
            }
        }
    }
}

#Preview {
    NotificationAnnouncementDetail(
        notification: StudentNotificationModel(
            notificationID: "test-id",
            sender: StudentSender(
                userID: "user-id",
                userName: "The Real Admin",
                imageURL: ""
            ),
            message: "This is a test announcement message",
            notificationType: "ANNOUNCEMENT",
            relatedEntityId: "test-id",
            isRead: false,
            createdAt: "Tuesday, 02 December 2025 19:27:01",
            updatedAt: "Tuesday, 02 December 2025 19:27:01"
        )
    )
    .environmentObject(LanguageManager.shared)
}

