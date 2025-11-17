
import SwiftUI
import UIKit
struct ProfileStaffView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    @StateObject var authViewModel = AuthViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject var alert = NativeAlertManager.shared
    @StateObject private var adminProfileViewModel = ProfileAdminViewModel()
        
    @AppStorage("push_notification") var isPushNotification: Bool = true
    @State var isShowChangeLanguage: Bool = false
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    var role: UserRoles = .staff
    var body: some View {
        NavigationStack{
            ScrollView{
                ZStack{
                    VStack(alignment: .leading){
                        ProfileContent(adminProfileViewModel: adminProfileViewModel, role: .staff)
                        SettingSection(isShowChangeLanguage: $isShowChangeLanguage)
                        PolicySection(policies: policyViewModel.mockPolicies)
                        PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                            alert.showConfirmation(title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_logout"), message: LanguageManager.shared.localizedString(forKey: "this_will_remove_all_your_cache_data"), confirmAction: {
                                Task {
                                    await authViewModel.logout()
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
                    await adminProfileViewModel.loadAdminProfile()
                }
                .refreshable {
                    await adminProfileViewModel.loadAdminProfile()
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
        .nativeAlert(alert: $alert.alert)
        .navigationTitle(languageManager.localizedString(forKey: "profile"))
    }
}
#Preview {
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
