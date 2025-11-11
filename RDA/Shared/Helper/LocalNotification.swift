import Foundation
import UserNotifications
class LocalNotificationManager{
    let weekdays = [2,3,4,5,6]
    static var shared = LocalNotificationManager()
    
    
    func askPermission(){
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]){ success, error in
                DispatchQueue.main.async {
                    if success {
                        print("Success!")
                        UserDefaultsManager.shared.isPushNotificationEnabled = true
                    } else {
                        print("Error: \(error?.localizedDescription ?? "Unknown error")")
                        UserDefaultsManager.shared.isPushNotificationEnabled = false
                    }
                }
            }
    }
    
    func getPermissionStatus(completion: @escaping (Bool) -> Void) {
            UNUserNotificationCenter.current().getNotificationSettings { settings in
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

import Combine

class UserDefaultsManager: ObservableObject {
    static let shared = UserDefaultsManager()
    
    @Published var isPushNotificationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isPushNotificationEnabled, forKey: "isPushNotificationEnabled")
        }
    }
    
    private init() {
        let defaults = UserDefaults.standard
        
        // Check if key exists
        if defaults.object(forKey: "isPushNotificationEnabled") == nil {
            // Set default value (first launch)
            
            defaults.set(true, forKey: "isPushNotificationEnabled")
            self.isPushNotificationEnabled = true
        } else {
            // Load existing value
            self.isPushNotificationEnabled = defaults.bool(forKey: "isPushNotificationEnabled")
        }
        
        syncNotificationPermissionToToggle()
    }
    
    func togglePushNotification() {
        isPushNotificationEnabled.toggle()
    }
}


extension UserDefaultsManager {
    /// Sync local toggles with the real system permission.
    /// - If not granted: force toggle OFF.
    /// - If granted: keep the stored toggle (do nothing).
    func syncNotificationPermissionToToggle() {
        LocalNotificationManager.shared.getPermissionStatus { status in
                    
            // If the system doesn't allow notifications, force the UI toggle OFF
            if !status {
                DispatchQueue.main.async{
                    self.isPushNotificationEnabled = false
                }
            }
            // If granted, leave isNotificationEnabled as-is (use stored value)
        }
    }
}
