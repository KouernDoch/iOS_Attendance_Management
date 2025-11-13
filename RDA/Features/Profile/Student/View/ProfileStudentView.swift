
import SwiftUI
import UIKit
struct ProfileStudentView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject var  policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject var authViewModel = AuthViewModel()
    @StateObject private var adminProfileViewModel = ProfileAdminViewModel()
         
    @State var isShowChangeLanguage: Bool = false
    @State var isPushNotification: Bool = true
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    var role: UserRoles = .student
    @State var isPush: Bool = false
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading){
                    ProfileContent(adminProfileViewModel: adminProfileViewModel, role: .student)
                    SettingSection(isShowChangeLanguage: $isShowChangeLanguage)
                    PolicySection(policies: policyViewModel.mockPolicies)
                    PrimaryButton(title: "logout", icon: "iphone.and.arrow.right.outward", backgroundColor: Color.error, action: {
                        Task{
//                            Authentication.shared.logout()
                            await authViewModel.logout()
                        }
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
        }
        .navigationTitle(languageManager.localizedString(forKey:  "profile"))
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
