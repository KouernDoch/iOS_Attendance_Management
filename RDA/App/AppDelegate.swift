import Foundation
import SwiftKeychainWrapper
import UIKit
import UserNotifications
import FirebaseCore
import FirebaseAnalytics
import FirebaseMessaging

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate{
    static var orientationLock = UIInterfaceOrientationMask.portrait
    
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Configure navigation bar appearance
        NavigationBarManager.shared.configureNavigationBar()
        
        // Set up notification center delegate
        UNUserNotificationCenter.current().delegate = self
        
        return true
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.sound, .banner, .badge, .list])
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return AppDelegate.orientationLock
    } 
    
    // implement remote push notification
    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert,.badge,.sound]) { success, error in
            if success {
                DispatchQueue.main.async {
                    application.registerForRemoteNotifications()
                }
            }
           
        }
        
        FirebaseApp.configure()
        Messaging.messaging().delegate = self
        
        return true
    }
    
    // assign apn token to device token
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        
        // log device token
        let deviceID = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        KeychainWrapper.standard.set(deviceID, forKey: Authentication.KeychainKey.deviceID.rawValue)
        print("device token",deviceID)
    }
    
    // handle fcm token
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        if let fcmToken = fcmToken{
            KeychainWrapper.standard.set(fcmToken, forKey: Authentication.KeychainKey.fcmToken.rawValue)
            print("fcm token: \(fcmToken)")
        }
    }
}



//class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
//    static var orientationLock = UIInterfaceOrientationMask.portrait
//    
//    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
//        
//        // Configure navigation bar appearance
//        NavigationBarManager.shared.configureNavigationBar()
//        
//        // Set up notification center delegate
//        UNUserNotificationCenter.current().delegate = self
//        
//        // ✅ Configure Firebase
//        FirebaseApp.configure()
//        Messaging.messaging().delegate = self
//        
//        // ✅ Request permission for notifications (only on real device)
//        #if targetEnvironment(simulator)
//        print("💡 Running on Simulator — using mock tokens")
//        
//        // Simulated Device ID
//        let simulatedDeviceId = "12345678-90ab-cdef-1234-567890abcdef"
//        KeychainWrapper.standard.set(simulatedDeviceId, forKey: Authentication.KeychainKey.deviceID.rawValue)
//        
//        // Simulated FCM Token
//        let simulatedFcmToken = "dGVzdF9mY21fdG9rZW5fYWRtaW5femV4eXN3ZGN2YnJubXNwaXFxb2xnamhraGZkc2F6eHl3dXRjcXBvaWUycnR5dWkzb3BsYWtz"
//        KeychainWrapper.standard.set(simulatedFcmToken, forKey: Authentication.KeychainKey.fcmToken.rawValue)
//        
//        print("🆔 Simulated Device ID:", simulatedDeviceId)
//        print("📱 Simulated FCM Token:", simulatedFcmToken)
//        
//        #else
//        // 🔔 Real device — request push permission
//        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
//            if success {
//                DispatchQueue.main.async {
//                    application.registerForRemoteNotifications()
//                }
//            } else if let error = error {
//                print("❌ Notification permission error:", error)
//            }
//        }
//        #endif
//        
//        return true
//    }
//    
//    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
//        completionHandler([.sound, .banner, .badge, .list])
//    }
//    
//    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
//        return AppDelegate.orientationLock
//    }
//    
//    
//    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
//        Messaging.messaging().apnsToken = deviceToken
//        
//        let deviceID = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
//        KeychainWrapper.standard.set(deviceID, forKey: Authentication.KeychainKey.deviceID.rawValue)
//        print("📱 Real Device Token:", deviceID)
//    }
//    
//
//    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
//        if let fcmToken = fcmToken {
//            KeychainWrapper.standard.set(fcmToken, forKey: Authentication.KeychainKey.fcmToken.rawValue)
//            print("🔥 Real FCM Token:", fcmToken)
//        }
//    }
//}
