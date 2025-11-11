import SwiftUI
import UIKit

struct ProfileStudentView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject var policyViewModel = PolicyViewModel()
    @StateObject private var auth = Authentication.shared
    @StateObject var authViewModel = AuthViewModel()
    
    @State var isShowChangeLanguage: Bool = false
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    var role: UserRoles = .student
    
    @ObservedObject private var userDefaultsManager = UserDefaultsManager.shared
    private let localNotificationManager = LocalNotificationManager.shared
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    ProfileContent(role: .student)
                    
                    SettingSection(
                        isPushNotification: $userDefaultsManager.isPushNotificationEnabled,
                        isShowChangeLanguage: $isShowChangeLanguage
                    )
                    PolicySection(policies: policyViewModel.mockPolicies)
                    PrimaryButton(
                        title: "logout",
                        icon: "iphone.and.arrow.right.outward",
                        backgroundColor: .error
                    ) {
                        Task {
                            await authViewModel.logout()
                        }
                    }
                    .padding(.vertical, 8)
                }
                .padding(.horizontal)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(languageManager.localizedString(forKey: "profile"))
        .onAppear {
            // Ensure UI reflects actual permission state
            localNotificationManager.getPermissionStatus { granted in
                DispatchQueue.main.async {
                    userDefaultsManager.isPushNotificationEnabled = granted
                }
            }
        }
    }
}

#Preview {
    ProfileStudentView()
        .environmentObject(LanguageManager.shared)
}
