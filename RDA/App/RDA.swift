import SwiftUI
@main
struct RDA: App {
    @StateObject var languageManager = LanguageManager.shared
    @AppStorage("appearance") private var selectedAppearance: Appearance = .system
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject private var auth = Authentication.shared
    @StateObject private var tracker = RealTimeSchoolTracker.shared
    @StateObject var center = CenterViewModel()
    @StateObject var profileViewModel = ProfileAdminViewModel()
    var colorScheme: ColorScheme? {
        switch selectedAppearance {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil
        }
    }
    @State private var isSplash: Bool = true
    @StateObject var alert = NativeAlertManager.shared
    
    @Environment(\.scenePhase) var scenePhase
    var body: some Scene {
        WindowGroup {
            Group {
                if isSplash {
                    Splash()
                } else if auth.loggedIn {
                    ContentView()
                        .environmentObject(languageManager)
                        .environment(\.locale, languageManager.currentLocale)
                        .environmentObject(tracker)
                        .preferredColorScheme(colorScheme)
                        .onAppear {
                            UNUserNotificationCenter.current().delegate = appDelegate
                        }
                        .nativeAlert(alert: $alert.alert)
                        .onChange(of: scenePhase){ newPhase in
                            if newPhase == .active{
                                Task{
                                    await Authentication.shared.checkAndRefreshIfNeeded()
                                    await center.getCurrentCenter()
                                }
                            }
                        }
                } else {
                    WelcomeScreen()
                        .environmentObject(languageManager)
                        .environment(\.locale, languageManager.currentLocale)
                }
            }
            .task {
                try? await Task.sleep(nanoseconds: 800_000_000)
                withAnimation(.easeInOut(duration: 0.35)) { isSplash = false }
            }
        }
    }
}

