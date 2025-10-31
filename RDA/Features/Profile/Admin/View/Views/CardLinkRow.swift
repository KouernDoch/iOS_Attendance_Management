import SwiftUI

struct CardLinkRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    var body: some View {
        NavigationLink(destination: SetRulesView()) {
            HStack(spacing: 12){
                ListItem(icon: "time", name: "Set Rules", description: "You can set your rules", size: 36)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.gra)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .padding(12)
        .background(Color.whi)
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}


