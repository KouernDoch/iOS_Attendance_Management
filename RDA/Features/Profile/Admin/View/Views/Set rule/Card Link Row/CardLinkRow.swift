import SwiftUI

struct CardLinkRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    var body: some View {
        NavigationLink(destination: GenerationListView()) {
            HStack(spacing: 12){
                ListItem(icon: "setRule", name: "Set Rules", description: "You can set your rules", size: 27)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.gra)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
    }
}


#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}
