import SwiftUI
@main
struct RDA: App {
    @StateObject var languageManager = LanguageManager.shared
    @AppStorage("appearance") private var selectedAppearance: Appearance = .system
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @State private var isSplash: Bool = true
    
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
        appearance.configureWithDefaultBackground()
        let titleFont = UIFont(name: LanguageManager().getFont(),
                               size: UIFont.preferredFont(forTextStyle: .title2).pointSize)
        ?? UIFont.preferredFont(forTextStyle: .title2)
        
        let largeTitleFont = UIFont(name: LanguageManager().getFont(),
                                    size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize)
        ?? UIFont.preferredFont(forTextStyle: .largeTitle)
        
        appearance.titleTextAttributes = [
            .font: titleFont
        ]
        appearance.largeTitleTextAttributes = [
            .font: largeTitleFont
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
    
    
    var body: some Scene {
        WindowGroup {
            if isSplash {
                Splash()
                    .onAppear{
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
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
