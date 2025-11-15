import SwiftUI
struct ProfileAdminView: View{
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject var languageManager: LanguageManager = LanguageManager()
    @StateObject var adminProfileViewModel = ProfileAdminViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject var authViewModel = AuthViewModel()
    
    @AppStorage("push_notification") var isPushNotification: Bool = true
    @State var isShowChangeLanguage: Bool = false
    @State var expandedPolicyId: UUID? = nil
    @State var isShowSetRule: Bool = false
    @State var hint: String = "Select"
    var role: UserRoles = .admin
    
        var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading){
                    ProfileContent(adminProfileViewModel: adminProfileViewModel, role: .admin)
                    SettingSection(isShowChangeLanguage: $isShowChangeLanguage)
                    FormDownloadExcell()
                        .padding(.bottom)
                        .padding(.top, 8)
                }
                .padding(.horizontal)
            }
            .scrollIndicators(.hidden)
            .task {
                await adminProfileViewModel.loadAdminProfile()
            }
            .refreshable {
                await adminProfileViewModel.loadAdminProfile()
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        isShowSetRule = true
                    }) {
                        Label {
                            Text(LanguageManager.shared.localizedString(forKey: "set_rule"))
                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        } icon: {
                            Image(colorScheme == .dark ? "set_role_icon_light": "set_role_icon")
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
                            Text(LanguageManager.shared.localizedString(forKey: "sign_out"))
                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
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
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
