import SwiftUI
struct SetRule: View {
    @StateObject var  policyViewModel = PolicyViewModel()
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    @State private var text: String = ""
    let placeholder: String = "add your message"
    
    @StateObject var languageManager = LanguageManager()
    
    var body: some View {
        NavigationStack{
            ZStack {
                Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                ScrollView{
                    VStack(spacing: 12){
                        NotificationSettingsSection()
                            .environmentObject(languageManager)
                    }
                    .padding()
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle(languageManager.localizedString(forKey: "rule_settings"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
#Preview{
    SetRule()
        .environmentObject(LanguageManager.shared)
}
