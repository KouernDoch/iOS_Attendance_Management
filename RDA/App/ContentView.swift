import SwiftUI

struct ContentView: View {
    var biometricManager = BiometricManager.shared
//    private let role: UserRoles = .staff
    private let role: UserRoles = AuthViewModel().getUserRole()
    var notification: LocalNotificationManager = LocalNotificationManager()
    @StateObject private var tracker = RealTimeSchoolTracker()
    @StateObject private var pinCodeViewModel : PinCodeViewModel = PinCodeViewModel()

    init(){
        notification.askPermission()
        notification.reminder()
    }
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var language: LanguageManager
    @State private var selectedTab = 0
    @State var checkBio = true
    @State var isUnlockBio: Bool = false
    @State private var showingAlert = false
    
    @State private var showPinCode = false
    @State private var navigateToPinCode = false
    
    var body: some View {
        NavigationStack {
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
                        isUnlockBio = false
                        biometricManager.workWithBio{_ in
                            if tracker.isInSchool{
                                isUnlockBio = true
                            }else{
                                isUnlockBio = false
                                showingAlert = true
                            }
                            print("Biometric authentication successful!")
                        }
                    }
                }
            }
            .edgesIgnoringSafeArea(.bottom)
            .onAppear{
                if biometricManager.isSupportBiometric(){
                    switch biometricManager.biometricType(){
                    case .faceID:
                        print("Working with FaceID")
                        self.checkBio = true
                        break;
                    case .touchID:
                        print("Working with TouchID")
                        self.checkBio = false
                        break;
                    default:
                        break;
                    }
                }else{
//                    navigateToPinCode = true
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
//            .navigationDestination(isPresented: $navigateToPinCode){
//                if !showPinCode {
//                    PINCodeView()
//                } else {
//                    
//                }
//            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
