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
    func workWithBio(completionHandler: @escaping (Bool) -> Void) {
        //  create a new LAContext everytime for each scan
        let context = LAContext()
        let reason = "Authenticate to continue"

        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                               localizedReason: reason) { success, error in
            DispatchQueue.main.async {
                if success {
                    completionHandler(true)
                } else {
                    print("Biometric error:", error?.localizedDescription ?? "Unknown error")
                    completionHandler(false)
                }
            }
        }
    }
}
