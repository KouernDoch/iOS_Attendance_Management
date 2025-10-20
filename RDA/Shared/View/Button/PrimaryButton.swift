import SwiftUI

struct PrimaryButton: View {
    @EnvironmentObject var languageManager: LanguageManager
    var title: String
    var action: () -> Void
    var backgroundColor: Color = .blue
    var textColor: Color = .white
    var cornerRadius: CGFloat = 12
    
    var body: some View {
        Button(action: action) {
            Text(languageManager.localizedString(forKey: title))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            
                .foregroundColor(textColor)
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
                .background(backgroundColor)
                .cornerRadius(cornerRadius)
                .shadow(radius: 2)
        }
        .buttonStyle(CustomButtonStyle())
    }
}
