import SwiftUI

struct ContentView: View {
    var biometricManager = BiometricManager.shared
    private let role: UserRoles = AuthViewModel().getUserRole()
    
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
                    
                    switch selectedTab {
                    case 0:
                        if role == .admin{
                            StudentHome()
//                            HomeView(isUnlocked: $isUnlockBio)
                        }else{
//                            StudentHome()
                            HomeView(isUnlocked: $isUnlockBio)
                        }
                    case 1:
                        Text("")
//                        RequestView(role: role)
                    case 2:
                        if role == .admin{
                            ScheduleView()
                        }else{
                            EmptyView()
                        }
                    case 3:
                        if role == .admin{
                            AttendenceView()
                        }else{
                            Text("Student / Staff")
                        }
                    case 4:
                        if role == . admin {
                            ProfileAdminView()
                        }else if role == .staff{
                            ProfileStaffView()
                        }else{
                            ProfileStudentView()
                        }
                    default:
                        HomeView(isUnlocked: $isUnlockBio)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                VStack {
                    CustomTabBar(selectedTab: $selectedTab, checkBio: $checkBio, role: role) {
                        isUnlockBio = false
                        biometricManager.workwithbio {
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
