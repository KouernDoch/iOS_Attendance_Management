//import SwiftUI
//import UIKit
//
//struct ProfileStudentView: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme
//    
//    @StateObject var policyViewModel = PolicyViewModel()
//    @StateObject private var auth = Authentication.shared
//    @StateObject var authViewModel = AuthViewModel()
//    
//    @State var isShowChangeLanguage: Bool = false
//    @State var expandedPolicyId: UUID? = nil
//    @State var hint: String = "Select"
//    var role: UserRoles = .student
//    
//    @ObservedObject private var userDefaultsManager = UserDefaultsManager.shared
//    private let localNotificationManager = LocalNotificationManager.shared
//    
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(alignment: .leading) {
//                    ProfileContent(role: .student)
//                    
//                    SettingSection(
//                        isPushNotification: $userDefaultsManager.isPushNotificationEnabled,
//                        isShowChangeLanguage: $isShowChangeLanguage
//                    )
//                    PolicySection(policies: policyViewModel.mockPolicies)
//                    PrimaryButton(
//                        title: "logout",
//                        icon: "iphone.and.arrow.right.outward",
//                        backgroundColor: .error
//                    ) {
//                        Task {
//                            await authViewModel.logout()
//                        }
//                    }
//                    .padding(.vertical, 8)
//                }
//                .padding(.horizontal)
//            }
//            .scrollIndicators(.hidden)
//        }
//        .navigationTitle(languageManager.localizedString(forKey: "profile"))
//        .onAppear {
//            // Ensure UI reflects actual permission state
//            localNotificationManager.getPermissionStatus { granted in
//                DispatchQueue.main.async {
//                    userDefaultsManager.isPushNotificationEnabled = granted
//                }
//            }
//        }
//    }
//}
//
//#Preview {
//    ProfileStudentView()
//        .environmentObject(LanguageManager.shared)
//}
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
                    .onChange(of: userDefaultsManager.isPushNotificationEnabled) { newValue in
                        handleNotificationToggleChange(newValue)
                    }
                    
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
            syncNotificationState()
        }
        .alert("Notifications Disabled", isPresented: $showPermissionAlert) {
            Button("Cancel", role: .cancel) {
                userDefaultsManager.isPushNotificationEnabled = false
            }
            Button("Open Settings") {
                openAppSettings()
            }
        } message: {
            Text("Notifications are disabled for this app. Please enable them in Settings to receive reminders.")
        }
    }
    
    // MARK: - Helper Methods
    
    private func syncNotificationState() {
        // Sync UI with actual system permission when view appears
        localNotificationManager.getPermissionStatus { granted in
            DispatchQueue.main.async {
                // Only update if there's a mismatch
                if !granted && userDefaultsManager.isPushNotificationEnabled {
                    print("⚠️ Permission denied but toggle is ON - fixing state")
                    userDefaultsManager.isPushNotificationEnabled = false
                } else if granted && userDefaultsManager.isPushNotificationEnabled {
                    // Ensure notifications are scheduled if both permission and toggle are ON
                    print("✅ Permission granted and toggle ON - ensuring reminders are scheduled")
                    localNotificationManager.scheduleReminders()
                }
            }
        }
    }
    
    @State private var showPermissionAlert = false
    
    private func handleNotificationToggleChange(_ newValue: Bool) {
        if newValue {
            // User wants to enable - check current permission status
            localNotificationManager.getPermissionStatus { currentStatus in
                DispatchQueue.main.async {
                    if currentStatus {
                        // Already have permission - just schedule
                        localNotificationManager.scheduleReminders()
                    } else {
                        // Check if permission was previously denied
                        UNUserNotificationCenter.current().getNotificationSettings { settings in
                            DispatchQueue.main.async {
                                if settings.authorizationStatus == .denied {
                                    // Previously denied - must go to Settings
                                    print("🚫 Permission previously denied - showing Settings alert")
                                    userDefaultsManager.isPushNotificationEnabled = false
                                    showPermissionAlert = true
                                } else if settings.authorizationStatus == .notDetermined {
                                    // First time - request permission
                                    print("❔ First time requesting permission")
                                    localNotificationManager.askPermission { granted in
                                        DispatchQueue.main.async {
                                            if granted {
                                                print("✅ Permission granted - scheduling reminders")
                                                localNotificationManager.scheduleReminders()
                                                userDefaultsManager.isPushNotificationEnabled = true
                                            } else {
                                                print("❌ Permission denied")
                                                userDefaultsManager.isPushNotificationEnabled = false
                                                showPermissionAlert = true
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } else {
            // User wants to disable
            print("🔕 Disabling notifications")
            localNotificationManager.cancelNotifications()
        }
    }
    
    private func openAppSettings() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        if UIApplication.shared.canOpenURL(settingsUrl) {
            UIApplication.shared.open(settingsUrl)
        }
    }
}

#Preview {
    ProfileStudentView()
        .environmentObject(LanguageManager.shared)
}
