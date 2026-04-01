import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var language: LanguageManager
    
    @EnvironmentObject var tracker: RealTimeSchoolTracker
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    @StateObject var profileViewModel = ProfileAdminViewModel()
    
    @State private var selectedTab = 0
    @State private var checkBio = true
    @State private var isUnlockBio: Bool = false
    @State private var showingAlert = false
    
    @State private var showBiometricFailureAlert = false
    @State private var biometricErrorMessage = ""
    @State private var biometricAttemptCount = 0

    let role: UserRoles = AuthViewModel().getUserRole()
    var biometricManager = BiometricManager.shared
    
    @StateObject var center = CenterViewModel()
    
    @State var showPin: Bool = false
    
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @State private var showNoInternetSheet = false
    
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
                            .environmentObject(profileViewModel)
                            .environmentObject(pinCodeViewModel)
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
//            .navigationDestination(isPresented: $showPin) {
//                if tracker.isInSchool{
//                    PinView(showPin: $showPin)
//                        .environmentObject(pinCodeViewModel)
//                }
//            }
            .animation(.spring(), value: showBiometricFailureAlert)
            .onAppear {
                Task{
//                    await pinCodeViewModel.checkStatus()
                }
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
                Text(String(
                    format: language.localizedString(forKey: "distance_to_school_message"),
                    tracker.distanceToSchool >= 1000
                        ? String(format: "%.2f km", tracker.distanceToSchool / 1000)
                        : String(format: "%.0f m", tracker.distanceToSchool),
                    tracker.isInSchool ? "🏫" : "🚶‍♂️"
                )),
                isPresented: $showingAlert
            ) {
                Button(language.localizedString(forKey: "ok"), role: .cancel) { }
            }
        }
//        .onChange(of: pinCodeViewModel.isUnlocked){
//            if pinCodeViewModel.isUnlocked{
//                isUnlockBio = true
//            }else {
//                isUnlockBio = false
//            }
//        }
        .onAppear{
            Task{
                if !networkMonitor.isConnected {
                    showNoInternetSheet = true
                    return
                }
            }
        }
        .sheet(isPresented: $showNoInternetSheet) {
            NoInternetSheetView(
                networkMonitor: networkMonitor,
                isPresented: $showNoInternetSheet
            )
        }
        .onChange(of: showPin) { oldValue, newValue in
            if newValue == true {
                if !tracker.isInSchool {
                    showPin = false
                    showingAlert = true
                }
            }
        }
    }
    private func performBiometricAuth() {
        if !biometricManager.isDeviceOwnerAuthenticationAvailable() {
            print("System authentication unavailable - routing to PIN")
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
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1){
                        showingAlert = true
                    }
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
//                    showPin = true
                }
            }
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
