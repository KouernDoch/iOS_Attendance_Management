import SwiftUI

struct ContentView: View {
    var biometricManager = BiometricManager.shared
    let role: UserRoles = AuthViewModel().getUserRole()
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
                    Text(Authentication.shared.getRefreshToken() ?? "")
//                    Text(Authentication.shared.getCredentials(). ?? "")
                }
                .edgesIgnoringSafeArea(.bottom)
                
                // Custom Biometric Failure Alert Overlay
                if showBiometricFailureAlert {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            // Prevent dismissing by tapping outside
                        }
                }
            }
            .navigationDestination(isPresented: $showPin) {
                PINCodeView()
            }
            .animation(.spring(), value: showBiometricFailureAlert)
            .onAppear {
                // Check biometric support and route accordingly
                notification.askPermission()
                notification.cancelNotifications()
                if role != .admin {
                    print("Will push")
                        notification.reminder()
                }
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
                        break
                    }
                } else {
                    print("Device doesn't support biometric!")
                    // Automatically route to PIN setup
//                    showPin = true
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
                    
                    if biometricAttemptCount >= 2 {
                        biometricErrorMessage += "\n\n\(language.localizedString(forKey: "attempt")) \(biometricAttemptCount)"
                    }
                } else {
                    print("ℹ️ User cancelled biometric authentication")
                    biometricAttemptCount = 0
                    isUnlockBio = false
                    showPin = true
                }
            }
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
