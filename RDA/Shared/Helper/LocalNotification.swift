import Foundation
import UserNotifications
import Combine

class LocalNotificationManager {
    static let shared = LocalNotificationManager()
    private init() {}
    
    let weekdays = [2, 3, 4, 5, 6]

    func askPermissionIfFirstTime() {
        let defaults = UserDefaults.standard
        let hasAskedKey = "hasAskedForNotificationPermission"
        
        if !defaults.bool(forKey: hasAskedKey) {
            defaults.set(true, forKey: hasAskedKey)
            
            askPermission { granted in
                DispatchQueue.main.async {
                    UserDefaultsManager.shared.isPushNotificationEnabled = granted
                    if granted {
                        print("Notifications enabled")
                        self.reminder()
                    } else {
                        print("Notifications denied")
                    }
                }
            }
        } else {
            // Already asked — just check current status
            getPermissionStatus { granted in
                DispatchQueue.main.async {
                    UserDefaultsManager.shared.isPushNotificationEnabled = granted
                }
            }
        }
    }
    
    func askPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                if let error = error {
                    print("Error requesting permission: \(error.localizedDescription)")
                    completion(false)
                    return
                }
                completion(granted)
            }
    }

    func getPermissionStatus(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                print("Notifications are allowed.")
                completion(true)
            case .denied:
                print("Notifications are denied.")
                completion(false)
            case .notDetermined:
                print("❔ Permission not determined yet.")
                completion(false)
            @unknown default:
                print("Unknown notification status.")
                completion(false)
            }
        }
    }
    func cancelNotifications(){
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("Cancel notification!")
    }
    
    func reminder(){
        sentRemiderCheckinNotification()
        sentRemiderCheckoutNotification()
    }
    
    func sentRemiderCheckinNotification(){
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
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    func sentRemiderCheckoutNotification(){
        let content = UNMutableNotificationContent()
        content.title = "Time to Check Out ⏰"
        content.subtitle = "You’ve done a great job today!"
        content.body = "Don’t forget to check out after 5:00 PM to complete your day. 👏"
        content.sound = .default
              
        for weekday in weekdays {
            var dateComponents = DateComponents()
            dateComponents.hour = 17
            dateComponents.minute = 05
            dateComponents.weekday = weekday

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
}

