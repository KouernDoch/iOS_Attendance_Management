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
        //        WindowGroup {
        //            Group {
        //                if isSplash {
        //                    Splash()
        //                } else if auth.loggedIn {
        //                    ContentView()
        //                        .environmentObject(languageManager)
        //                        .environment(\.locale, languageManager.currentLocale)
        //                        .preferredColorScheme(colorScheme)
        //                        .onAppear {
        //                            UNUserNotificationCenter.current().delegate = appDelegate
        //                        }
        //                } else {
        //                    WelcomeScreen()
        //                }
        //            }
        //            .task {
        //                try? await Task.sleep(nanoseconds: 800_000_000)
        //                withAnimation(.smooth) { isSplash = false }
        //            }
        //        }
        //        .environmentObject(languageManager)
        //    }
        WindowGroup{
            NotificationToggleView()
        }
    }
}
