import SwiftUI
@main
struct RDA: App {
    @StateObject var languageManager = LanguageManager.shared
    @AppStorage("appearance") private var selectedAppearance: Appearance = .system
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject private var auth = Authentication.shared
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
    var body: some Scene {
        WindowGroup {
            if isSplash {
                Splash()
                    .onAppear{
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            isSplash = false
                        }
                    }
            }else{
                if auth.loggedIn{
                    ContentView()
                        .environment(\.locale, languageManager.currentLocale)
                        .preferredColorScheme(colorScheme)
                        .onAppear{
                            UNUserNotificationCenter.current().delegate = appDelegate
                        }
                }else{
                    WelcomeScreen()
                }
            }
        }
        .environmentObject(languageManager)
    }
}
