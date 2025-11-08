
import SwiftUI
import UIKit
struct ProfileStaffView: View{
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
    var role: UserRoles = .staff
    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading){
                    Text("\(Authentication.shared.getCredentials().refreshToken)")
                    ProfileContent(role: .staff)
                    SettingSection(isPushNotification: $isPushNotification, isShowChangeLanguage: $isShowChangeLanguage)
                    PolicySection(policies: policyViewModel.mockPolicies)
                    PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                        Task{
//                            auth.logout()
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
        .onAppear {
            loadUserData()
        }
        .navigationTitle(languageManager.localizedString(forKey: "profile"))
    }
    private func loadUserData() {
        
            name = "Name"
            email = "Email"
            imageUrl = "Image"
        
    }
}
#Preview {
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
