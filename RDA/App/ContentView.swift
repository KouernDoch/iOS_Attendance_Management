//import SwiftUI
//
//struct ContentView: View {
//    var biometricManager = BiometricManager.shared
////    private let role: UserRoles = .staff
//    private let role: UserRoles = AuthViewModel().getUserRole()
//    var notification: LocalNotificationManager = LocalNotificationManager()
//    @StateObject private var tracker = RealTimeSchoolTracker.shared
//    
//    @Environment(\.colorScheme) var colorScheme
//    @EnvironmentObject var language: LanguageManager
//    @State private var selectedTab = 0
//    @State var checkBio = true
//    @State var isUnlockBio: Bool = false
//    @State private var showingAlert = false
//    
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 0){
//                ZStack {
//                    Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
//                    CheckScreenWithRole(selectedTab: $selectedTab, isUnlockBio: $isUnlockBio, role: role)
//                        .onChange(of: language.currentLocale) { oldValue, newValue in
//                            NavigationBarManager.shared.configureNavigationBar()
//                            NavigationBarManager.shared.refreshNavigationAppearance()
//                        }
//                }
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                VStack {
//                    CustomTabBar(selectedTab: $selectedTab, checkBio: $checkBio, role: role) {
//                        isUnlockBio = false
//                        biometricManager.workWithBio{ isSuccess, _  in
//                            if isSuccess {
//                                print("Hello")
//                                
//                                if tracker.isInSchool && checkBio {
//                                    isUnlockBio = true
//                                    print("Biometric authentication successful!")
//                                }else{
//                                    isUnlockBio = false
//                                    showingAlert = true
//                                }
//                                
//                            }else{
//                                print("Flase")
//                            }
//                            
//                        }
//                    }
//                }
//            }
//            .edgesIgnoringSafeArea(.bottom)
//            .onAppear{
//                if role != .admin{
//                    notification.askPermission()
//                    notification.reminder()
//                }
//                if biometricManager.isSupportBiometric(){
//                    switch biometricManager.biometricType(){
//                    case .faceID:
//                        print("Working with FaceID")
////                        self.checkBio = true
//                        break;
//                    case .touchID:
//                        print("Working with TouchID")
////                        self.checkBio = true
//                        break;
//                    default:
//                        break;
//                    }
//                }else{
//                    print("device doesn't support biometric!")
//                }
//            }
//            .alert(
//                Text(
//                    String(
//                        format: language.localizedString(forKey: "distance_to_school_message"),
//                        tracker.distanceToSchool,
//                        tracker.isInSchool ? "🏫" : "🚶‍♂️"
//                    )
//                ),
//                isPresented: $showingAlert
//            ) {
//                Button(language.localizedString(forKey: "ok"), role: .cancel) { }
//            }
//        }
//    }
//}
//
//#Preview {
//    ContentView()
//        .environmentObject(LanguageManager.shared)
//}
import SwiftUI

struct ContentView: View {
    var biometricManager = BiometricManager.shared
//    private let role: UserRoles = .staff
    private let role: UserRoles = AuthViewModel().getUserRole()
    var notification: LocalNotificationManager = LocalNotificationManager()
    @StateObject private var tracker = RealTimeSchoolTracker.shared
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var language: LanguageManager
    @State private var selectedTab = 0
    @State var checkBio = true
    @State var isUnlockBio: Bool = false
    @State private var showingAlert = false
    
    // NEW: States for biometric failure handling
    @State private var showBiometricFailureAlert = false
    @State private var biometricErrorMessage = ""
    @State private var biometricAttemptCount = 0
    
    @State var showPin: Bool = false
    
    @StateObject private var storage = UserDefaultsManager.shared
    

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0){
                    ZStack {
                        Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                        CheckScreenWithRole(selectedTab: $selectedTab, isUnlockBio: $isUnlockBio, role: role)
                            .onChange(of: language.currentLocale) { oldValue, newValue in
                                NavigationBarManager.shared.configureNavigationBar()
                                NavigationBarManager.shared.refreshNavigationAppearance()
                            }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    VStack {
                        CustomTabBar(selectedTab: $selectedTab, checkBio: $checkBio, role: role) {
                            performBiometricAuth()
                        }
                    }
                }
                .edgesIgnoringSafeArea(.bottom)
                
                // Custom Biometric Failure Alert Overlay
                if showBiometricFailureAlert {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            // Prevent dismissing by tapping outside
                        }
                    
                    BiometricFailureAlertView(
                        errorMessage: biometricErrorMessage,
                        attemptCount: biometricAttemptCount,
                        onRetry: {
                            showBiometricFailureAlert = false
                            // Small delay before retry
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                performBiometricAuth()
                            }
                        },
                        onSetupPIN: {
                            showBiometricFailureAlert = false
                            showPin = true
                        },
                        onCancel: {
                            showBiometricFailureAlert = false
                            biometricAttemptCount = 0
                            isUnlockBio = false
                        }
                    )
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .navigationDestination(isPresented: $showPin) {
                PINCodeView()
            }
            .animation(.spring(), value: showBiometricFailureAlert)
            .onAppear {
                // Check biometric support and route accordingly
                notification.askPermission()
                if biometricManager.isSupportBiometric() {
                    switch biometricManager.biometricType() {
                    case .faceID:
                        print("Working with FaceID")
                        break
                    case .touchID:
                        print("Working with TouchID")
                        break
                    default:
                        print("Biometric type not recognized")
                        // Route to PIN setup
                        showPin = true
                        break
                    }
                } else {
                    print("Device doesn't support biometric!")
                    // Automatically route to PIN setup
//                    showPin = true
                }
            }
            .onChange(of: storage.isPushNotificationEnabled){
                notification.cancelNotifications()
                if role != .admin && storage.isPushNotificationEnabled {
                    print("Will push")
                    if storage.isPushNotificationEnabled{
                        notification.reminder()
                    }
                }
            }
            .alert(
                Text(
                    String(
                        format: language.localizedString(forKey: "distance_to_school_message"),
                        tracker.distanceToSchool,
                        tracker.isInSchool ? "🏫" : "🚶‍♂️"
                    )
                ),
                isPresented: $showingAlert
            ) {
                Button(language.localizedString(forKey: "ok"), role: .cancel) { }
            }
        }
    }
    
    // MARK: - Biometric Authentication Function
    private func performBiometricAuth() {
        // Check if biometrics is available first
        if !biometricManager.isSupportBiometric() {
            print("Biometrics not supported - routing to PIN")
            showPin = true
            return
        }
        
        isUnlockBio = false
        biometricAttemptCount += 1
        
        biometricManager.workWithBio { isSuccess, errorMessage in
            if isSuccess {
                print("Biometric authentication successful!")
                biometricAttemptCount = 0
                
                if tracker.isInSchool && checkBio {
                    isUnlockBio = true
                } else {
                    isUnlockBio = false
                    showingAlert = true
                }
            } else {
                // Check if user cancelled (errorMessage is nil)
                if let error = errorMessage {
                    print("Biometric failed: \(error)")
                    biometricErrorMessage = error
                    
                    // Check if biometric is not available or not enrolled
                    if error.contains("not available") || error.contains("not enrolled") {
                        // Route to PIN setup instead of showing alert
                        showPin = true
                        biometricAttemptCount = 0
                        return
                    }
                    
                    // Add attempt count info after multiple failures
                    if biometricAttemptCount >= 2 {
                        biometricErrorMessage += "\n\n\(language.localizedString(forKey: "attempt")) \(biometricAttemptCount)"
                    }
                    
                    // Show custom alert
                    showBiometricFailureAlert = true
                } else {
                    // User cancelled - reset without showing alert
                    print("ℹ️ User cancelled biometric authentication")
                    biometricAttemptCount = 0
                    isUnlockBio = false
                    showPin = true
                }
            }
        }
    }
}

// MARK: - Custom Biometric Failure Alert View
struct BiometricFailureAlertView: View {
    let errorMessage: String
    let attemptCount: Int
    let onRetry: () -> Void
    let onSetupPIN: () -> Void  // NEW: Added PIN setup action
    let onCancel: () -> Void
    
    @EnvironmentObject var language: LanguageManager
    
    var body: some View {
        VStack(spacing: 25) {
            // Icon
            Image(systemName: attemptCount >= 3 ? "exclamationmark.triangle.fill" : "faceid")
                .font(.system(size: 60))
                .foregroundColor(attemptCount >= 3 ? .orange : .red)
            
            // Title
            Text(language.localizedString(forKey: "authentication_failed"))
                .font(.title2)
                .bold()
            
            // Error Message
            Text(errorMessage)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
                .fixedSize(horizontal: false, vertical: true)
            
            // Warning after multiple attempts
            if attemptCount >= 3 {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                    Text(language.localizedString(forKey: "multiple_attempts_warning"))
                }
                .font(.caption)
                .foregroundColor(.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
            }
            
            Divider()
                .padding(.horizontal)
            
            // Action Buttons
            VStack(spacing: 12) {
                Button(action: onRetry) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text(language.localizedString(forKey: "try_again"))
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                // NEW: Setup PIN button after 2 attempts
                if attemptCount >= 2 {
                    Button(action: onSetupPIN) {
                        HStack {
                            Image(systemName: "lock.fill")
                            Text(language.localizedString(forKey: "setup_pin"))
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                
                Button(action: onCancel) {
                    Text(language.localizedString(forKey: "cancel"))
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        )
        .padding(.horizontal, 40)
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
