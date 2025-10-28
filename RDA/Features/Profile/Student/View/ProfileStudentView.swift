
import SwiftUI
import UIKit
struct ProfileStudentView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject var authViewModel = AuthViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    @AppStorage("push_notification") var isPushNotification: Bool = true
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
    
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading){
                List{
                    VStack(alignment: .leading){
                        ProfileInformation(role: role, imageUrl: $imageUrl, name: $name, email: $email)
                            .frame(maxWidth: .infinity)
                    }
                    .listRowInsets(.none)
                    .padding(.vertical, 6)
                    SettingSection(isPushNotification: $isPushNotification, isShowChangeLanguage: $isShowChangeLanguage)
                    PolicySection(policies: policyViewModel.mockPolicies)
                    
                    PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                        auth.logout()
                    })
                    .listRowInsets(EdgeInsets())
                    .padding(.vertical, 12)
                    .listRowBackground(Color.clear)
                }
                .scrollIndicators(.hidden)
                .listStyle(.insetGrouped)
                .listRowSpacing(8)
            }
        }
        .navigationTitle(languageManager.localizedString(forKey:  "profile"))
        .onAppear {
            loadUserData()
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
