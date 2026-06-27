import SwiftUI
struct ListItem: View {
    @EnvironmentObject var languageManager: LanguageManager
    var icon: String?
    var name: String
    var description: String?
    var size: CGFloat = 22
    var body: some View {
        HStack(spacing: 16) {
            if icon == "scope"{
                Image(systemName: "scope")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            }else if icon == "location.app"{
                Image(systemName: "location.app")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            }else{
                Image(icon ?? "")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            }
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
