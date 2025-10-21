import SwiftUI

struct Splash: View {
    @StateObject var languageManager = LanguageManager()
    var body: some View {
        NavigationStack{
            ZStack{
                Color.background.ignoresSafeArea(.all)
                VStack(alignment: .center, spacing: 16){
                    Spacer()
                    HStack{
                        Image("AppIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: .infinity)
                            .padding(32)
                    }
                    Spacer()
                    Text("Attendance Record Dailly")
                        .foregroundStyle(Color.prime)
                        .font(.custom(languageManager.getEngilshFontBold(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
                        .padding(.horizontal)
                }
            }
            .preferredColorScheme(.light)
        }
    }
}
#Preview {
    Splash()
        .environmentObject(LanguageManager.shared)
}
