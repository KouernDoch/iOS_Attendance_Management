import SwiftUI

struct ContentView: View {
    var biometricManager = BiometricManager.shared
    private let role: UserRoles = AuthViewModel().getUserRole()
    var notification: LocalNotificationManager = LocalNotificationManager()
    @StateObject private var tracker = RealTimeSchoolTracker()

    init(){
        notification.askPermission()
    }
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var language: LanguageManager
    @State private var selectedTab = 0
    @State var checkBio = true
    @State var isUnlockBio: Bool = false
    
    private var isAllowToCheck: Bool {
            tracker.isInSchool && isUnlockBio
        }
    @State private var showingAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0){
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                    CheckScreenWithRole(selectedTab: $selectedTab, isUnlockBio: .constant(isAllowToCheck), role: role)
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
                            isUnlockBio = true
                            if !tracker.isInSchool{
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
                    print("device not support biometric!")
                }
            }
            .alert(language.localizedString(forKey: "You are outside school!\(tracker.distanceToSchool)m from schol"), isPresented: $showingAlert) {
                Button("OK", role: .cancel) {
                    
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
