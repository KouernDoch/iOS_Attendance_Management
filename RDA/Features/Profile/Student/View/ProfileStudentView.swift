
import SwiftUI
import UIKit
struct ProfileStudentView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject var authViewModel = AuthViewModel()
         
    @State var isShowChangeLanguage: Bool = false
    @State var isPushNotification: Bool = true
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    var role: UserRoles = .student
    
    
    @StateObject private var storage = UserDefaultsManager.shared
    @State var isPush =  UserDefaultsManager.shared.isPushNotificationEnabled

    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading){
                    ProfileContent(role: .student)
                    SettingSection(isPushNotification: $isPush, isShowChangeLanguage: $isShowChangeLanguage)
                    PolicySection(policies: policyViewModel.mockPolicies)
                    PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                        Task{
                            await authViewModel.logout()
                        }
                    })
                    .padding(.bottom)
                    .padding(.top, 8)
                }
                .padding(.horizontal)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(languageManager.localizedString(forKey:  "profile"))
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
import Combine

class UserDefaultsManager: ObservableObject {
    static let shared = UserDefaultsManager()
    @Published var isPushNotificationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isPushNotificationEnabled, forKey: "isPushNotificationEnabled")
        }
    }
    private init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "isPushNotificationEnabled") == nil {
            defaults.set(true, forKey: "isPushNotificationEnabled")
            self.isPushNotificationEnabled = true
        } else {
            self.isPushNotificationEnabled = defaults.bool(forKey: "isPushNotificationEnabled")
        }
    }
    
    func togglePushNotification() {
        isPushNotificationEnabled.toggle()
    }
}
