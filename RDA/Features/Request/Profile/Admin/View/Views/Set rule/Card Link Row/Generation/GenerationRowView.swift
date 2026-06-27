import SwiftUI
struct GenerationRowView: View {
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @EnvironmentObject var languageManager: LanguageManager
    var generationName: String?
    var body: some View {
        HStack(spacing: 12){
            ListItem(icon: "gen_set_rule", name: generationName ?? "" , description: languageManager.localizedString(forKey: "select_generation"), size: 27)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.gra)
        }
    }
}
