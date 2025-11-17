import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var language: LanguageManager
    
    @StateObject private var tracker = RealTimeSchoolTracker.shared
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    
    @State private var selectedTab = 0
    @State private var checkBio = true
    @State private var isUnlockBio: Bool = false
    @State private var showingAlert = false
    
    @State private var showBiometricFailureAlert = false
    @State private var biometricErrorMessage = ""
    @State private var biometricAttemptCount = 0

    let role: UserRoles = AuthViewModel().getUserRole()
    var biometricManager = BiometricManager.shared
    @State var showPin: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0){
                    ZStack {
                        Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                        CheckScreenWithRole(selectedTab: $selectedTab, isUnlockBio: $isUnlockBio, overViewModel: OvertimeRequestViewModel.shared, role: role)
                            .onChange(of: language.currentLocale) { oldValue, newValue in
                                NavigationBarManager.shared.configureNavigationBar()
                                NavigationBarManager.shared.refreshNavigationAppearance()
                            }
                        
//                        PrimaryButton(title: "Check Status", action: {
//                            Task{
//                                await pinCodeViewModel.checkStatus()
//                            }
//                        })
//                        
//                        Text(String(describing: pinCodeViewModel.hasPIN))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    VStack {
                        CustomTabBar(selectedTab: $selectedTab, checkBio: $checkBio, role: role) {
                            performBiometricAuth()
                        }
                    }
                }
                .edgesIgnoringSafeArea(.bottom)
                if showBiometricFailureAlert {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            // prevent dissmiss click outsite
                        }
                }
            }
            .navigationDestination(isPresented: $showPin) {
                PinView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
            }
            .animation(.spring(), value: showBiometricFailureAlert)
            .onAppear {
                //                LocalNotificationManager.shared.askPermission(completion: <#(Bool) -> Void#>)
                //                LocalNotificationManager.shared.cancelNotifications()
                if role != .admin {
                    LocalNotificationManager.shared.scheduleReminders()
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
        .onChange(of: pinCodeViewModel.isUnlocked){
            isUnlockBio = true
        }
    }
    private func performBiometricAuth() {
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
                if let error = errorMessage {
                    print("Biometric failed: \(error)")
                    biometricErrorMessage = error
                    if error.contains("not available") || error.contains("not enrolled") {
                        showPin = true
                        biometricAttemptCount = 0
                        return
                    }
                    
                    if biometricAttemptCount >= 2 {
                        biometricErrorMessage += "\n\n\(language.localizedString(forKey: "attempt")) \(biometricAttemptCount)"
                    }
                } else {
                    print("User cancelled biometric authentication")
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
