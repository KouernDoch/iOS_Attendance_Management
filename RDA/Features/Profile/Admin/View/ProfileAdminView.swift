import SwiftUI
import UIKit
struct ProfileAdminView: View{
//    init() {
//        let appearance = UINavigationBarAppearance()
//        appearance.configureWithDefaultBackground()
//        let titleFont = UIFont(name: LanguageManager().getFont(),
//                               size: UIFont.preferredFont(forTextStyle: .title2).pointSize)
//        ?? UIFont.preferredFont(forTextStyle: .title2)
//        
//        let largeTitleFont = UIFont(name: LanguageManager().getFont(),
//                                    size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize)
//        ?? UIFont.preferredFont(forTextStyle: .largeTitle)
//        
//        appearance.titleTextAttributes = [
//            .font: titleFont
//        ]
//        appearance.largeTitleTextAttributes = [
//            .font: largeTitleFont
//        ]
//        
//        UINavigationBar.appearance().standardAppearance = appearance
//        UINavigationBar.appearance().scrollEdgeAppearance = appearance
//        UINavigationBar.appearance().compactAppearance = appearance
//    }
    
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject var authViewModel = AuthViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    @State var isPushNotification: Bool = false
    @State var isShowChangeLanguage: Bool = false
    @StateObject private var auth = Authentication.shared
    @State var imageUrl: String = "https://ik.imagekit.io/vfwwuqb8c/student5.png?updatedAt=1760629751498"
    @State var name: String = "Nhanh Kimson"
    @State var email: String = "nhanhkimson.kshrd@gmail.com"
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    @State private var scrollOffset: CGFloat = 0
    @State private var isScrollingUp: Bool = false
    var role: UserRoles = .admin
    
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading){
                List{
                    VStack(alignment: .leading){
                        ProfileInformation(role: .admin, imageUrl: $imageUrl, name: $name, email: $email)
                            .frame(maxWidth: .infinity)
                    }
                    .listRowInsets(.none)
                    .padding(.vertical, 6)
                    SettingSection(isPushNotification: $isPushNotification, isShowChangeLanguage: $isShowChangeLanguage)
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
        .onAppear {
            loadUserData()
        }
        .navigationTitle(languageManager.localizedString(forKey: "profile"))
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
    ProfileAdminView()
        .environmentObject(LanguageManager.shared)
}
