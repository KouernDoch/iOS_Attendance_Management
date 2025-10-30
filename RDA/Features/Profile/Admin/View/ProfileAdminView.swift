import SwiftUI
import UIKit
struct ProfileAdminView: View{
    @StateObject var languageManager: LanguageManager = LanguageManager()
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
    var role: UserRoles = .admin
    
    var body: some View {
        NavigationView{
            VStack(alignment: .leading){
                List{
                    VStack(alignment: .leading){
                        ProfileInformation(role: .admin, imageUrl: $imageUrl, name: $name, email: $email)
                            .frame(maxWidth: .infinity)
                    }
                    .listRowInsets(.none)
                    .padding(.vertical, 6)
                    SettingSection(isPushNotification: $isPushNotification, isShowChangeLanguage: $isShowChangeLanguage)
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                    PrimaryButton(title: "Hello", action: {})
                }
                .scrollIndicators(.hidden)
                .listStyle(.insetGrouped)
                .listRowSpacing(8)
            }
        }
        .onAppear {
            loadUserData()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        // Set rule action
                    }) {
                        Label {
                            Text("Set rule")
                        } icon: {
                            Image("set_role_icon")
                                .renderingMode(.original)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 38, height: 38)
                        }
                    }

                    Button(role: .destructive, action: {
                        Task { auth.logout() }
                    }) {
                        Label {
                            Text("Sign out")
                        } icon: {
                            Image("logout_icon")
                                .renderingMode(.original)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 38, height: 38)
                        }
                    }
                    .menuStyle(.automatic)
                    .shadow(radius: 4)
                } label: {
                    Image("more")
                        .renderingMode(.original)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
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
    ContentView()
        .environmentObject(LanguageManager.shared)
}

struct ImageAsset: View {
    var image: String?
    var size: CGFloat?
    var body: some View {
        Image(image ?? "")
            .resizable()
            .scaledToFit()
            .frame(width: size ?? 24, height: size ?? 24)
    }
}
