import SwiftUI

private struct ContainerWidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat { 0 }
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct NoneNotification: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @State private var containerWidth: CGFloat = 0
    
    var body: some View {
        VStack(alignment: .center, spacing: 15){
            Image("no_notification")
                .resizable()
                .scaledToFit()
                .frame(width: containerWidth > 0 ? containerWidth * 0.7 : nil)
                .frame(maxWidth: .infinity)
            Text("No Notifications")
                .bold()
                .font(.custom(languageManager.getFont(), size: 16))
                .foregroundStyle(colorScheme == .dark ? .white : .black)
            Text("You haven't received any \n notification yet")
                .multilineTextAlignment(.center)
                .font(.custom(languageManager.getFont(), size: 14))
                .foregroundStyle(colorScheme == .dark ? .white : .gra)
            
        }
        .frame(maxWidth: .infinity)
        .background(
            GeometryReader { geo in
                Color.clear.preference(key: ContainerWidthPreferenceKey.self, value: geo.size.width)
            }
        )
        .onPreferenceChange(ContainerWidthPreferenceKey.self) { containerWidth = $0 }
    }
}
#Preview {
    NoneNotification()
        .environmentObject(LanguageManager.shared)
}
