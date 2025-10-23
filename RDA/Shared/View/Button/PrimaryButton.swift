import SwiftUI

struct PrimaryButton: View {
    @EnvironmentObject var languageManager: LanguageManager
    var title: String
    var icon: String?
    var backgroundColor: Color = .blue
    var textColor: Color = .white
    var isInfinity: Bool = true
    var shadow: CGFloat = 2
    var cornerRadius: CGFloat = 12
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack{
                if let icon_ = icon {
                    Image(systemName: icon_)
                    Image(icon_)
                }
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                
            }
            .foregroundColor(textColor)
            .padding(.vertical, 12)
            .padding(.horizontal, 24)
            .frame(maxWidth: isInfinity ? .infinity : .none)
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .shadow(radius: shadow)
        }
        .buttonStyle(CustomButtonStyle())
    }
}
#Preview {
    PrimaryButton(title: "Hello", action: {
        
    })
    .environmentObject(LanguageManager.shared)
}
