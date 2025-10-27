import SwiftUI

struct ContentView: View {
    var biometricManager = BiometricManager.shared
    private let role: UserRoles = AuthViewModel().getUserRole()
    init() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        let titleFont = UIFont(name: LanguageManager().getFont(),
                               size: UIFont.preferredFont(forTextStyle: .title2).pointSize)
        ?? UIFont.preferredFont(forTextStyle: .title2)
        
        let largeTitleFont = UIFont(name: LanguageManager().getFont(),
                                    size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize)
        ?? UIFont.preferredFont(forTextStyle: .largeTitle)
        
        appearance.titleTextAttributes = [
            .font: titleFont
        ]
        appearance.largeTitleTextAttributes = [
            .font: largeTitleFont
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
    }
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var language: LanguageManager
    @State private var selectedTab = 0
    @State var checkBio = true
    @State var isUnlockBio: Bool = false
    var body: some View {
        NavigationStack {
            VStack(spacing: 0){
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                    CheckScreenWithRole(selectedTab: $selectedTab, isUnlockBio: $isUnlockBio, role: role)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                VStack {
                    CustomTabBar(selectedTab: $selectedTab, checkBio: $checkBio, role: role) {
                        isUnlockBio = false
                        biometricManager.workWithBio{_ in 
                            isUnlockBio = true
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
                        print("FaceID")
                        self.checkBio = true
                        break;
                    case .touchID:
                        print("TouchID")
                        self.checkBio = false
                        break;
                    default:
                        break;
                    }
                }else{
                    print("device not support biometric!")
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
