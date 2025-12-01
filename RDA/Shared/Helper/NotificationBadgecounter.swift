import Foundation
import UIKit
import UserNotifications

class NotificationBadgeCounter: ObservableObject {
    static let shared = NotificationBadgeCounter()
    
    @Published var badge: Int = 0 {
        didSet {
            UserDefaults.standard.set(badge, forKey: "appBadgeCount")
        }
    }
    
    private init() {
        badge = UserDefaults.standard.integer(forKey: "appBadgeCount")
    }
    
    func incrementBadge() {
        badge += 1
        updateAppBadge()
    }
    
    func decrementBadge() {
        badge = max(0, badge - 1)
        updateAppBadge()
    }
    
    func setBadge(_ count: Int) {
        badge = max(0, count)
        updateAppBadge()
    }
    
    func clearBadge() {
        badge = 0
        updateAppBadge()
    }
    
    private func updateAppBadge() {
        DispatchQueue.main.async {
            if #available(iOS 16.0, *) {
                UNUserNotificationCenter.current().setBadgeCount(self.badge) { error in
                    if let error = error {
                        print("Error setting badge: \(error)")
                    } else {
                        print("Badge set to: \(self.badge)")
                    }
                }
            } else {
                UIApplication.shared.applicationIconBadgeNumber = self.badge
            }
        }
    }
}
