import SwiftUI

struct MarqeeLabel: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    let label: String
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 15){
                    if(colorScheme == .dark){
                        Image(systemName: "person.fill")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundStyle(.white)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            Text(languageManager.localizedString(forKey: text))
                                .foregroundStyle(.white)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                                .lineLimit(1)
                        }
                    } else {
                        Image(systemName: "person.fill")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundStyle(.prime)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            Text(languageManager.localizedString(forKey: text))
                                .foregroundStyle(.gra)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                                .lineLimit(1)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    (colorScheme == .light ? Color.gray.opacity(0.13) : Color.white.opacity(0.05))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            (colorScheme == .light ? Color.clear : Color.gray.opacity(0.6)),
                            lineWidth: 1
                        )
                }
                .cornerRadius(10)
            }
        }
    }
}

//#Preview {
//    HStack {
//        MarqeeLabel(label: "Stand By instructor", text: "Chetre Bonna MengLy")
//        MarqeeLabel(label: "Stand By instructor", text: "Chetre")
//    }
//    .environmentObject(LanguageManager.shared)
//}
