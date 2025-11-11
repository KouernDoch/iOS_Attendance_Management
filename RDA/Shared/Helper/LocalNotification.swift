//import Foundation
//import UserNotifications
//class LocalNotificationManager{
//    let weekdays = [2,3,4,5,6]
//    static var shared = LocalNotificationManager()
//    
//    
//    func askPermission(){
//        UNUserNotificationCenter.current()
//            .requestAuthorization(options: [.alert, .sound, .badge]){ success, error in
//                DispatchQueue.main.async {
//                    if success {
//                        print("Success!")
//                        UserDefaultsManager.shared.isPushNotificationEnabled = true
//                    } else {
//                        print("Error: \(error?.localizedDescription ?? "Unknown error")")
//                        UserDefaultsManager.shared.isPushNotificationEnabled = false
//                    }
//                }
//            }
//    }
//    
//    func getPermissionStatus(completion: @escaping (Bool) -> Void) {
//            UNUserNotificationCenter.current().getNotificationSettings { settings in
//                switch settings.authorizationStatus {
//                case .authorized, .provisional, .ephemeral:
//                    print("📱 Notifications are allowed.")
//                    completion(true)
//                case .denied:
//                    print("🚫 Notifications are denied.")
//                    completion(false)
//                case .notDetermined:
//                    print("❔ Permission not determined yet.")
//                    completion(false)
//                @unknown default:
//                    print("⚠️ Unknown notification status.")
//                    completion(false)
//                }
//            }
//        }
//    
//    func cancelNotifications(){
//        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
//        print("Cancel notification!")
//    }
//    
//    func reminder(){
//        sentRemiderCheckinNotification()
//        sentRemiderCheckoutNotification()
//    }
//    
//    func sentRemiderCheckinNotification(){
//        let content = UNMutableNotificationContent()
//        content.title = "Good Morning ☀️"
//        content.subtitle = "Ready for a productive day?"
//        content.body = "Make sure to check in before 8:00 AM and earn your streak!"
//        content.sound = .default
//        
//        for weekday in weekdays {
//            var dateComponents = DateComponents()
//            dateComponents.hour = 7
//            dateComponents.minute = 55
//            dateComponents.weekday = weekday
//            
//            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
//            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
//            UNUserNotificationCenter.current().add(request)
//        }
//    }
//    
//    func sentRemiderCheckoutNotification(){
//        let content = UNMutableNotificationContent()
//        content.title = "Time to Check Out ⏰"
//        content.subtitle = "You’ve done a great job today!"
//        content.body = "Don’t forget to check out after 5:00 PM to complete your day. 👏"
//        content.sound = .default
//              
//        for weekday in weekdays {
//            var dateComponents = DateComponents()
//            dateComponents.hour = 17
//            dateComponents.minute = 05
//            dateComponents.weekday = weekday
//
//            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
//            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
//            UNUserNotificationCenter.current().add(request)
//        }
//    }
//}


import Foundation
import UserNotifications

class LocalNotificationManager {
    let weekdays = [2, 3, 4, 5, 6]
    static var shared = LocalNotificationManager()
    
    // FIXED: Added completion handler to return permission result
    func askPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { success, error in
                DispatchQueue.main.async {
                    if success {
                        print("✅ Notification permission granted!")
                        completion(true)
                    } else {
                        print("❌ Notification permission denied: \(error?.localizedDescription ?? "Unknown error")")
                        completion(false)
                    }
                }
            }
    }
    
    func getPermissionStatus(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .authorized, .provisional, .ephemeral:
                    print("📱 Notifications are allowed.")
                    completion(true)
                case .denied:
                    print("🚫 Notifications are denied.")
                    completion(false)
                case .notDetermined:
                    print("❔ Permission not determined yet.")
                    completion(false)
                @unknown default:
                    print("⚠️ Unknown notification status.")
                    completion(false)
                }
            }
        }
    }
    
    func cancelNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🔕 All notifications cancelled!")
    }
    
    func scheduleReminders() {
        // Cancel existing notifications first to avoid duplicates
        cancelNotifications()
        
        sentReminderCheckinNotification()
        sentReminderCheckoutNotification()
        print("📅 Reminders scheduled successfully!")
    }
    
    private func sentReminderCheckinNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Good Morning ☀️"
        content.subtitle = "Ready for a productive day?"
        content.body = "Make sure to check in before 8:00 AM and earn your streak!"
        content.sound = .default
        
        for weekday in weekdays {
            var dateComponents = DateComponents()
            dateComponents.hour = 7
            dateComponents.minute = 55
            dateComponents.weekday = weekday
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "checkin-\(weekday)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("❌ Error scheduling check-in notification: \(error)")
                }
            }
        }
    }
    
    private func sentReminderCheckoutNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Time to Check Out ⏰"
        content.subtitle = "You've done a great job today!"
        content.body = "Don't forget to check out after 5:00 PM to complete your day. 👏"
        content.sound = .default
              
        for weekday in weekdays {
            var dateComponents = DateComponents()
            dateComponents.hour = 17
            dateComponents.minute = 5
            dateComponents.weekday = weekday

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "checkout-\(weekday)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("❌ Error scheduling check-out notification: \(error)")
                }
            }
        }
    }
}

import Foundation
import Combine

class UserDefaultsManager: ObservableObject {
    static let shared = UserDefaultsManager()
    
    private let notificationKey = "isPushNotificationEnabled"
    
    @Published var isPushNotificationEnabled: Bool {
        didSet {
            // Save to UserDefaults whenever the value changes
            UserDefaults.standard.set(isPushNotificationEnabled, forKey: notificationKey)
            print("💾 Saved notification preference: \(isPushNotificationEnabled)")
        }
    }
    
    private init() {
        // Load saved value or use default (true)
        self.isPushNotificationEnabled = UserDefaults.standard.object(forKey: notificationKey) != nil
            ? UserDefaults.standard.bool(forKey: notificationKey)
            : true
        
        print("📂 Loaded notification preference: \(isPushNotificationEnabled)")
        
        // Sync with actual system permission
        syncNotificationPermissionToToggle()
    }
    
    /// Sync local toggle with the real system permission.
    /// - If not granted: force toggle OFF
    /// - If granted: keep the stored toggle value
    func syncNotificationPermissionToToggle() {
        LocalNotificationManager.shared.getPermissionStatus { [weak self] status in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                // If system denies permission, force toggle OFF
                if !status && self.isPushNotificationEnabled {
                    print("⚠️ System permission denied - forcing toggle OFF")
                    self.isPushNotificationEnabled = false
                }
                
                // If permission is granted and toggle is ON, ensure notifications are scheduled
                if status && self.isPushNotificationEnabled {
                    print("✅ Synced: Permission granted and toggle ON - scheduling reminders")
                    LocalNotificationManager.shared.scheduleReminders()
                }
            }
        }
    }
    
    /// Handle toggle changes with proper permission flow
    func handleNotificationToggle(newValue: Bool, completion: @escaping (Bool) -> Void) {
        if newValue {
            // User wants to enable notifications
            LocalNotificationManager.shared.getPermissionStatus { [weak self] currentStatus in
                if currentStatus {
                    // Already authorized - just schedule
                    print("✅ Already authorized - scheduling reminders")
                    LocalNotificationManager.shared.scheduleReminders()
                    completion(true)
                } else {
                    // Need to request permission
                    print("❔ Requesting notification permission...")
                    LocalNotificationManager.shared.askPermission { [weak self] granted in
                        if granted {
                            print("✅ Permission granted - scheduling reminders")
                            LocalNotificationManager.shared.scheduleReminders()
                            completion(true)
                        } else {
                            print("❌ Permission denied")
                            completion(false)
                        }
                    }
                }
            }
        } else {
            // User wants to disable notifications
            print("🔕 Disabling notifications")
            LocalNotificationManager.shared.cancelNotifications()
            completion(true)
        }
    }
}
