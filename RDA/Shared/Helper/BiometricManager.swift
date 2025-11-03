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
//    func workWithBio(completionHandler: @escaping (Bool) -> Void) {
//        //  create a new LAContext everytime for each scan
//        let context = LAContext()
//        let reason = "Authenticate to continue"
//
//        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
//                               localizedReason: reason) { success, error in
//            DispatchQueue.main.async {
//                if success {
//                    completionHandler(true)
//                } else {
//                    print("Biometric error:", error?.localizedDescription ?? "Unknown error")
//                    completionHandler(false)
//                }
//            }
//        }
//    }
    
    
    func workWithBio(completionHandler: @escaping (Bool) -> Void) {
            let context = LAContext()
            var error: NSError?
            
            // Check if Face ID can be evaluated
            if context.canEvaluatePolicy( .deviceOwnerAuthenticationWithBiometrics, error: &error) {
                // Face ID / Finger Print is available
                context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Unlock_using_FaceID/Finger_Print"
                ) { success, authError in
                    DispatchQueue.main.async {
                        if success {
                            print("✅ Auth success: update switch and save sta")
                            completionHandler(true)
                        } else {
                            print("Failed to Scan : \(authError?.localizedDescription ?? "Unknown")")
                            completionHandler(false)
                        }
                    }
                }
            } else {
                
                // Handle the error if Face ID is not allowed
                if let laError = error as? LAError {
                    switch laError.code {
                    case .biometryNotEnrolled:
                        print("Face ID is not set up.")
    //                    self.showSetUpFaceIDAlert()
                        completionHandler(false)
                    case .biometryLockout:
                        let reason =
                        "Face_ID_is_locked_Please_unlock_with_your_passcode."
                        print(reason)
                        context.evaluatePolicy(.deviceOwnerAuthentication,localizedReason: reason) { success, error in
                            DispatchQueue.main.async {
                                if success {
                                    // ✅ Auth success: update switch and save state
                                    // UserDefaults.saveFaceID = !UserDefaults.saveFaceID
                                    // cell.toggle.setOn(UserDefaults.saveFaceID,animated: true)
                                    // UserDefaults.standard.set(true, forKey: "ShowAllowFace")
                                    
                                    completionHandler(true)
                                    
                                } else {
                                    print("❌ Passcode auth failed: \(error?.localizedDescription ?? "Unknown error")")
                                    completionHandler(false)
                                }
                            }
                        }
                        
                    case .biometryNotAvailable:
                        print("Face ID is not available on this device.[User Denied / Don't Allow ]")
    //                    self.showAllowFaceIDAlert()
                        completionHandler(false)
                    case .userCancel:
                        print("User canceled Face ID authentication.")
                        completionHandler(false)
                    case .userFallback:
                        print("User chose to use passcode instead.")
                        completionHandler(false)
                    default:
                        print("Other error: \(laError)")
                        completionHandler(false)
                    }
                }
            }
        }
}
