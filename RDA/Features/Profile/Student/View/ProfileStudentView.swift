
import SwiftUI
import UIKit
struct ProfileStudentView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject private var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var alert = NativeAlertManager.shared
    @EnvironmentObject private var profileViewModel: ProfileAdminViewModel
    
    @State private var isShowChangeLanguage: Bool = false
    @State private var isPushNotification: Bool = true
    @State private var expandedPolicyId: UUID? = nil
    @State private var hint: String = "Select"
    var role: UserRoles = .student
    
    var body: some View {
        NavigationStack{
            ScrollView{
                ZStack{
                    VStack(alignment: .leading){
                        ProfileContent(role: .student)
                            .environmentObject(profileViewModel)
                        SettingSection(isShowChangeLanguage: $isShowChangeLanguage)
                        PolicySection(policyViewModel: policyViewModel)
                        PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                            alert.showConfirmation(title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_logout"), message: LanguageManager.shared.localizedString(forKey: "this_will_remove_all_your_cache_data"), confirmAction: {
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
                    if !profileViewModel.hasLoad{
                        await profileViewModel.fethcLoadProfile()
                    }
                    await policyViewModel.getAllRule(role: "STUDENT")
                }
                .refreshable {
                    await profileViewModel.loadAdminProfile()
                    await policyViewModel.getAllRule(role: "STUDENT")
                }
                if authViewModel.isLoading{
                    ProgressView {
                        HStack{
                            Image(systemName: "figure.run")
                            Text("Please wait..")
                        }
                        .foregroundStyle(Color.prime)
                    }
                    .controlSize(.regular)
                    .tint(Color.prime)
                }
                
            }
        }
        .navigationTitle(languageManager.localizedString(forKey:  "profile"))
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
