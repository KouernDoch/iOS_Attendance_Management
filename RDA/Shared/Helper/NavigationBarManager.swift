import SwiftUI

class NavigationBarManager {
    static let shared = NavigationBarManager()
    private var currentAppearance: UINavigationBarAppearance?
    
    // MARK: - Navigation Bar Configuration
    @available(iOS 13.0, *)
    func configureNavigationBar() {
        let titleFont = UIFont(name: LanguageManager().getFont(),
                               size: UIFont.preferredFont(forTextStyle: .title2).pointSize
        )
        
        let largeTitleFont = UIFont(name: LanguageManager().getFont(),
                                    size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize
        )
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.titleTextAttributes = [
            .font: titleFont ?? UIFont.preferredFont(forTextStyle: .title2)
        ]
        appearance.largeTitleTextAttributes = [
            .font: largeTitleFont ?? UIFont.preferredFont(forTextStyle: .largeTitle)
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        // UINavigationBar.appearance().compactAppearance = appearance
        // UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    func refreshNavigationAppearance() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            // This forces all navigation controllers to reload their appearance
            window.rootViewController?.setNeedsStatusBarAppearanceUpdate()
            window.subviews.forEach { view in
                view.removeFromSuperview()
                window.addSubview(view)
            }
        }
    }

}
