import SwiftUI

struct NoneNotification: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    
    var body: some View {
        VStack(alignment: .center, spacing: 15){
            Image("no_notification")
                .resizable()
                .scaledToFit()
                .containerRelativeFrame(.horizontal) { size, axis in
                        size * 0.7
                    }
            Text("No Notifications")
                .bold()
                .font(.custom(languageManager.getFont(), size: 16))
                .foregroundStyle(colorScheme == .dark ? .white : .black)
            Text("You haven't received any \n notification yet")
                .multilineTextAlignment(.center)
                .font(.custom(languageManager.getFont(), size: 14))
                .foregroundStyle(colorScheme == .dark ? .white : .gra)
            
        }
    }
}
#Preview {
    NoneNotification()
        .environmentObject(LanguageManager.shared)
}
