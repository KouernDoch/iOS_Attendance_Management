
import SwiftUI
import UIKit
struct ProfileStaffView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject private var alert = NativeAlertManager.shared
    @StateObject private var adminProfileViewModel = ProfileAdminViewModel()
    
    @State private var isShowChangeLanguage: Bool = false
    @State private var expandedPolicyId: UUID? = nil
    @State private var hint: String = "Select"
    
    var role: UserRoles = .staff
    var body: some View {
        NavigationStack{
            ScrollView{
                ZStack{
                    VStack(alignment: .leading){
                        ProfileContent(adminProfileViewModel: adminProfileViewModel, role: .staff)
                        SettingSection(isShowChangeLanguage: $isShowChangeLanguage)
                        PolicySection(policyViewModel: policyViewModel)
                        PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                            alert.showConfirmation(title: "are_you_sure_to_logout", message: "this_will_remove_all_your_cache_data", confirmAction: {
                                Task {
                                    await authViewModel.logout()
                                }
                            })
                        })
                        .padding(.bottom)
                        .padding(.top, 8)
                        Button("refresh token"){
                            Task {
                                try? await auth.refreshAccessToken()
                            }
                        }
                    }
                    .padding(.horizontal)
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
            .task {
                await adminProfileViewModel.loadAdminProfile()
                await policyViewModel.getAllRule(role: "STAFF")
            }
            .refreshable {
                await adminProfileViewModel.loadAdminProfile()
                await policyViewModel.getAllRule(role: "STAFF")
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(languageManager.localizedString(forKey: "profile"))
    }
}
#Preview {
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
