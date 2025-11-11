import Foundation
import UIKit
class NotificationHelper {
    static let shared = NotificationHelper()
    
    private init() {}
    
    func getPermissionStatus(completion: @escaping (NotificationPermissionStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                let status: NotificationPermissionStatus
                switch settings.authorizationStatus {
                case .authorized:
                    status = .authorized
                case .denied:
                    status = .denied
                case .notDetermined:
                    status = .notDetermined
                case .provisional:
                    status = .provisional
                case .ephemeral:
                    status = .ephemeral
                @unknown default:
                    status = .notDetermined
                }
                completion(status)
            }
        }
    }

    func requestPermission(completion: @escaping (Bool, NotificationPermissionStatus) -> Void) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Notification permission error: \(error.localizedDescription)")
                    }
                    
                    self.getPermissionStatus { status in
                        print(granted ? "Permission granted" : "Permission denied")
                        completion(granted, status)
                    }
                }
            }
    }

    func openAppSettings() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(settingsUrl) else {
            print("⚠️ Cannot open Settings URL")
            return
        }
        UIApplication.shared.open(settingsUrl)
    }
    
    func scheduleNotification(
        identifier: String,
        title: String,
        subtitle: String? = nil,
        body: String,
        dateComponents: DateComponents,
        repeats: Bool = true,
        completion: ((Error?) -> Void)? = nil
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        if let subtitle = subtitle {
            content.subtitle = subtitle
        }
        content.body = body
        content.sound = .default
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: repeats)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error scheduling notification '\(identifier)': \(error)")
                } else {
                    print("Notification '\(identifier)' scheduled")
                }
                completion?(error)
            }
        }
    }
    
    func cancelNotifications(withIdentifiers identifiers: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        print("Cancelled notifications: \(identifiers.joined(separator: ", "))")
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("All notifications cancelled")
    }
    
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
}
