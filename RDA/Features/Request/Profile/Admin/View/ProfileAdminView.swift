import SwiftUI
struct ProfileAdminView: View{
    @Environment(\.colorScheme) var colorScheme
    
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var adminProfileViewModel: ProfileAdminViewModel
    @StateObject private var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject private var alert = NativeAlertManager.shared
    @StateObject private var authViewModel = AuthViewModel()
    
    @State private var isShowChangeLanguage: Bool = false
    @State private var expandedPolicyId: UUID? = nil
    @State private var isShowSetRule: Bool = false
    @State private var isLogout: Bool = false
    @State private var hint: String = "Select"
    
    var role: UserRoles = .admin
    
        var body: some View {
        NavigationStack{
            ZStack{
                ScrollView{
                    VStack(alignment: .leading){
                        ProfileContent(role: .admin)
                            .environmentObject(adminProfileViewModel)
                        SettingSection(isShowChangeLanguage: $isShowChangeLanguage)
//                        FormDownloadExcell()
//                            .padding(.bottom)
//                            .padding(.top, 8)
                        PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                            alert.showConfirmation(title: "are_you_sure_to_logout", message: "this_will_remove_all_your_cache_data", confirmAction: {
                                Task {
                                    await authViewModel.logout()
                                    if authViewModel.logoutErrorMessage != nil{
                                       try await Authentication.shared.refreshAccessToken()
                                    }
                                }
                            })
                        })
                        .padding(.bottom)
                        .padding(.top, 8)
                        
                    }
                    .padding(.horizontal)
                }
                .scrollIndicators(.hidden)
                .task {
                    if !adminProfileViewModel.hasLoad{
                        await adminProfileViewModel.loadAdminProfile()
                    }
                }
                .refreshable {
                    await adminProfileViewModel.loadAdminProfile()
                }
                .disabled(authViewModel.isLoading)
                .overlay{
                    if authViewModel.isLoading{
                        ProgressView(languageManager.localizedString(forKey: "logout..."))
                    }
                }
            }
        }
//        .toolbar {
//            ToolbarItem(placement: .navigationBarTrailing) {
//                Menu {
//                    Button(action: {
//                        isShowSetRule = true
//                    }) {
//                        Label {
//                            Text(LanguageManager.shared.localizedString(forKey: "set_rule"))
//                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//                        } icon: {
//                            Image(colorScheme == .dark ? "set_role_icon_light": "set_role_icon")
//                                .renderingMode(.original)
//                                .resizable()
//                                .scaledToFit()
//                                .frame(width: 38, height: 38)
//                        }
//                    }
//                   
//                    Button(role: .destructive, action: {
//                        alert.showConfirmation(title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_logout"), message: LanguageManager.shared.localizedString(forKey: "this_will_remove_all_your_cache_data"), confirmAction: {
//                            Task {
//                                await authViewModel.logout()
//                                if authViewModel.logoutErrorMessage != nil{
//                                   try await Authentication.shared.refreshAccessToken()
//                                }
//                            }
//                        })
//                    }) {
//                        Label {
//                            Text(LanguageManager.shared.localizedString(forKey: "sign_out"))
//                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//                        } icon: {
//                            Image("logout_icon")
//                                .renderingMode(.original)
//                                .resizable()
//                                .scaledToFit()
//                                .frame(width: 38, height: 38)
//                        }
//                    }
//                    .menuStyle(.automatic)
//                    .shadow(radius: 4)
//                } label: {
//                    Image(colorScheme == .dark ? "moreAdminDark" : "more")
//                        .renderingMode(.original)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: 24, height: 24)
//                }
//            }
//        }
//        .navigationDestination(isPresented: $isShowSetRule) {
//            SetRule()
//        }
        .navigationTitle(languageManager.localizedString(forKey: "profile"))
    }
}
