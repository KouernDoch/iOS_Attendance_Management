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
    
    init() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground() // keeps dark/light mode colors
        
        // Safe title font
        let titleFont = UIFont(name: LanguageManager().getFont(),
                               size: UIFont.preferredFont(forTextStyle: .title2).pointSize)
        ?? UIFont.preferredFont(forTextStyle: .title2) // fallback if font not found
        
        let largeTitleFont = UIFont(name: LanguageManager().getFont(),
                                    size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize)
        ?? UIFont.preferredFont(forTextStyle: .largeTitle)
        
        appearance.titleTextAttributes = [
            .font: titleFont,
            .foregroundColor: UIColor.label
        ]
        appearance.largeTitleTextAttributes = [
            .font: largeTitleFont,
            .foregroundColor: UIColor.label
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
    
    
    var body: some Scene {
        WindowGroup {
            if auth.loggedIn{
                ContentView()
                    .environmentObject(languageManager)
                    .environment(\.locale, languageManager.currentLocale)
                    .preferredColorScheme(colorScheme)
                    .onAppear{
                        UNUserNotificationCenter.current().delegate = appDelegate
                    }
            }else{
                LoginView()
            }
        }
    }
}
