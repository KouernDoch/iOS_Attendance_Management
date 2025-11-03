
import SwiftUI
import UIKit
struct ProfileStudentView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject var authViewModel = AuthViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    @State var isPushNotification: Bool = true
    @State var isShowChangeLanguage: Bool = false
    @StateObject private var auth = Authentication.shared
    @State var imageUrl: String = "https://ik.imagekit.io/vfwwuqb8c/student5.png?updatedAt=1760629751498"
    @State var name: String = "Nhanh Kimson"
    @State var email: String = "nhanhkimson.kshrd@gmail.com"
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    @State private var scrollOffset: CGFloat = 0
    @State private var isScrollingUp: Bool = false
    var role: UserRoles = .student
    
    @StateObject private var storage = UserDefaultsManager.shared
    
    @State var isPush =  UserDefaultsManager.shared.isPushNotificationEnabled

    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading){
                    VStack(alignment: .leading){
                        ProfileInformation(role: role, imageUrl: $imageUrl, name: $name, email: $email)
                            .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color.whi)
                    .cornerRadius(12)
                    .overlay {
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                    }
                    SettingSection(isPushNotification: $isPush, isShowChangeLanguage: $isShowChangeLanguage)
                    PolicySection(policies: policyViewModel.mockPolicies)
                    PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                        auth.logout()
                    })
                    .padding(.bottom)
                    .padding(.top, 8)
                }
                .padding(.horizontal)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(languageManager.localizedString(forKey:  "profile"))
        .onAppear {
            loadUserData()
        }
        .onChange(of: isPushNotification){ newValue , oldValue in
            if isPushNotification == true{
                UserDefaultsManager.shared.togglePushNotification()
            }
        }
    }
    private func loadUserData() {
        if let user = authViewModel.getCurrentUserFromDefaults() {
            name = user.fullName
            email = user.email
            imageUrl = user.userInfo.imageURL
        }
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
        
        // Check if key exists
        if defaults.object(forKey: "isPushNotificationEnabled") == nil {
            // Set default value (first launch)
            
            defaults.set(true, forKey: "isPushNotificationEnabled")
            self.isPushNotificationEnabled = true
        } else {
            // Load existing value
            self.isPushNotificationEnabled = defaults.bool(forKey: "isPushNotificationEnabled")
        }
        
        syncNotificationPermissionToToggle()
    }
    
    func togglePushNotification() {
        isPushNotificationEnabled.toggle()
    }
}


extension UserDefaultsManager {
    /// Sync local toggles with the real system permission.
    /// - If not granted: force toggle OFF.
    /// - If granted: keep the stored toggle (do nothing).
    func syncNotificationPermissionToToggle() {
        LocalNotificationManager.shared.getPermissionStatus { status in
                    
            // If the system doesn't allow notifications, force the UI toggle OFF
            if !status {
                DispatchQueue.main.async{
                    self.isPushNotificationEnabled = false
                }
            }
            // If granted, leave isNotificationEnabled as-is (use stored value)
        }
    }
}
