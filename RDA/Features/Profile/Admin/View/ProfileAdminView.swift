import SwiftUI
struct ProfileAdminView: View{
    @StateObject var languageManager: LanguageManager = LanguageManager()
    @StateObject var authViewModel = AuthViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @Environment(\.colorScheme) var colorScheme
    @StateObject var adminProfileViewModel = ProfileAdminViewModel()
    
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
    
    @State var isShowSetRule: Bool = false
    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading){
                    ProfileContent(role: .admin)
                    SettingSection(isPushNotification: $isPushNotification, isShowChangeLanguage: $isShowChangeLanguage)
                    FormDownloadExcell()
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
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        isShowSetRule = true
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
                        Task {
                            await authViewModel.logout()
                        }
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
                    Image(colorScheme == .dark ? "moreAdminDark" : "more")
                        .renderingMode(.original)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
        }
        .navigationDestination(isPresented: $isShowSetRule) {
            SetRule()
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

struct ProfileContent: View {
    @StateObject var adminProfileViewModel = ProfileAdminViewModel()
    var role: UserRoles
    var body: some View {
        VStack(alignment: .leading) {
            let user = adminProfileViewModel.user
            if adminProfileViewModel.isLoading {
                ProgressView("Loading...")
            } else if let error = adminProfileViewModel.errorMessage {
                ErrorMessage(message: error)
            } else if user != nil {
                VStack{
                    ProfileInformation(
                        role: role,
                        imageUrl: user?.userInfo.imageURL ?? "",
                        name: user?.fullName ?? "",
                        email: user!.email
                    )
                }
                .padding()
                .background(Color.whi)
                .cornerRadius(12)
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                }
            }
        }
        .task {
            await adminProfileViewModel.loadAdminProfile()
        }
    }
}
