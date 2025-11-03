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
                        biometricManager.workWithBio{ isSuccess in
                            if isSuccess {
                                print("Hello")
                                
                                if tracker.isInSchool && checkBio {
                                    isUnlockBio = true
                                    print("Biometric authentication successful!")
                                }else{
                                    isUnlockBio = false
                                    showingAlert = true
                                }
                                
                            }else{
                                print("Flase")
                            }
                            
                        }
                    }
                }
            }
            .edgesIgnoringSafeArea(.bottom)
            .onAppear{
                if role != .admin{
                    notification.askPermission()
                    notification.reminder()
                }
                if biometricManager.isSupportBiometric(){
                    switch biometricManager.biometricType(){
                    case .faceID:
                        print("Working with FaceID")
//                        self.checkBio = true
                        break;
                    case .touchID:
                        print("Working with TouchID")
//                        self.checkBio = true
                        break;
                    default:
                        break;
                    }
                }else{
                    print("device doesn't support biometric!")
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
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
