//import Foundation
//import LocalAuthentication
//
//final class BiometricManager: ObservableObject {
//    static let shared = BiometricManager()
//    private init() {}
//
//    // Check if device supports biometrics
//    func isSupportBiometric() -> Bool {
//        let context = LAContext()
//        var error: NSError?
//        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
//    }
//
//    // Get type of biometric Face ID / Touch ID
//    func biometricType() -> LABiometryType {
//        let context = LAContext()
//        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
//        return context.biometryType
//    }
//
//    // Perform biometric authentication (scan every time)
////    func workWithBio(completionHandler: @escaping (Bool) -> Void) {
////        //  create a new LAContext everytime for each scan
////        let context = LAContext()
////        let reason = "Authenticate to continue"
////
////        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
////                               localizedReason: reason) { success, error in
////            DispatchQueue.main.async {
////                if success {
////                    completionHandler(true)
////                } else {
////                    print("Biometric error:", error?.localizedDescription ?? "Unknown error")
////                    completionHandler(false)
////                }
////            }
////        }
////    }
//    
//    
//    func workWithBio(completionHandler: @escaping (Bool) -> Void) {
//            let context = LAContext()
//            var error: NSError?
//            
//            // Check if Face ID can be evaluated
//            if context.canEvaluatePolicy( .deviceOwnerAuthenticationWithBiometrics, error: &error) {
//                // Face ID / Finger Print is available
//                context.evaluatePolicy(
//                    .deviceOwnerAuthentication,
//                    localizedReason: "Unlock_using_FaceID/Finger_Print"
//                ) { success, authError in
//                    DispatchQueue.main.async {
//                        if success {
//                            print("✅ Auth success: update switch and save sta")
//                            completionHandler(true)
//                        } else {
//                            print("Failed to Scan : \(authError?.localizedDescription ?? "Unknown")")
//                            completionHandler(false)
//                        }
//                    }
//                }
//            }
//        }
//}


import Foundation
import LocalAuthentication

final class BiometricManager: ObservableObject {
    static let shared = BiometricManager()
    private init() {}

    // Check if device supports biometrics
    func isSupportBiometric() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    // Get type of biometric Face ID / Touch ID
    func biometricType() -> LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }

    // Perform biometric authentication (scan every time)
    func workWithBio(completionHandler: @escaping (Bool, String?) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        // IMPORTANT: These settings prevent system alerts
        context.localizedFallbackTitle = ""  // Remove fallback button
        context.localizedCancelTitle = "Cancel"  // Customize cancel button
        
        // This is KEY: Set this to prevent the "Try Again" prompt from the system
        if #available(iOS 11.0, *) {
            context.interactionNotAllowed = false  // Allow user interaction
        }
        
        // Check if Face ID can be evaluated
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            // Face ID / Finger Print is available
            context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Unlock using FaceID/Finger Print"
            ) { success, authError in
                DispatchQueue.main.async {
//                    playSound(success: success)
                    playCustomSound(named: "succes", withExtension: "wav")
                    if success {
                        print("Auth success")
                        completionHandler(true, nil)
                    } else {
                        // Check if user cancelled - don't show popup for cancel
                        if let laError = authError as? LAError,
                           laError.code == .userCancel || laError.code == .systemCancel {
                            completionHandler(false, nil)  // Return nil to indicate cancel
                        } else {
                            let errorMessage = self.handleBiometricError(authError as? LAError)
                            print("Failed to Scan: \(errorMessage)")
                            completionHandler(false, errorMessage)
                        }
                    }
                }
            }
        } else {
            // Biometrics not available
            DispatchQueue.main.async {
                completionHandler(false, "Biometric authentication not available")
                print("Biometrics not supported")
            }
        }
    }

    // Handle different biometric error types
    private func handleBiometricError(_ error: LAError?) -> String {
        guard let error = error else {
            return "Unknown error occurred"
        }
        
        switch error.code {
        case .authenticationFailed:
            return "Authentication failed. Please try again."
        case .userCancel:
            return "Authentication was cancelled"
        case .userFallback:
            return "User chose to enter passcode"
        case .biometryNotAvailable:
            return "Biometric authentication not available"
        case .biometryNotEnrolled:
            return "No biometric data enrolled"
        case .biometryLockout:
            return "Too many failed attempts. Biometrics locked."
        case .appCancel, .systemCancel:
            return "Authentication was cancelled by system"
        case .invalidContext:
            return "Invalid authentication context"
        case .notInteractive:
            return "Authentication not interactive"
        default:
            return "Authentication failed. Please try again."
        }
    }
}
import AudioToolbox
import UIKit
func playSound(success: Bool){
    let generatetor = UINotificationFeedbackGenerator()
    generatetor.prepare()
    generatetor.notificationOccurred(success ? .success : .error)
    let soundID: SystemSoundID = success ? 1057 : 1000
    AudioServicesPlaySystemSound(soundID)
}

func playCustomSound(named name: String, withExtension ext: String) {
    guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
        print("Sound file not found")
        return
    }
    
    var soundID: SystemSoundID = 0
    AudioServicesCreateSystemSoundID(url as CFURL, &soundID)
    AudioServicesPlaySystemSound(soundID)
}
