import SwiftUI
struct ListItem: View {
    @EnvironmentObject var languageManager: LanguageManager
    var icon: String?
    var name: String
    var description: String?
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon ?? "exclamationmark.magnifyingglass")
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(languageManager.localizedString(forKey: name))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                
                if let desc = description {
                    Text(languageManager.localizedString(forKey: desc))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                        .foregroundStyle(.gray)
                }
            }
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
