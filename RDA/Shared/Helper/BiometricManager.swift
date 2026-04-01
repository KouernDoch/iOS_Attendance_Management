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
    
    // Check if device can authenticate owner (biometric or passcode).
    func isDeviceOwnerAuthenticationAvailable() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    // Get type of biometric Face ID / Touch ID
    func biometricType() -> LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }

    // Perform authentication with system fallback to passcode.
    func workWithBio(completionHandler: @escaping (Bool, String?) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        context.localizedFallbackTitle = "Use Passcode"
        context.localizedCancelTitle = "Cancel"
        
        // This is KEY: Set this to prevent the "Try Again" prompt from the system
        if #available(iOS 11.0, *) {
            context.interactionNotAllowed = false  // Allow user interaction
        }
        
        // Use device owner authentication so iOS can fall back to passcode.
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Authenticate to continue"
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
            // No system auth method available (rare, e.g. passcode not set).
            DispatchQueue.main.async {
                completionHandler(false, "Authentication is not available on this device")
                print("Device owner authentication not supported")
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
