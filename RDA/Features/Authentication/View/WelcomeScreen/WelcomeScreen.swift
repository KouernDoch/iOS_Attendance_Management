import SwiftUI
struct WelcomeScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var isLogin: Bool = false
    var body: some View {
        NavigationStack{
            ZStack(alignment: .top){
                Image(colorScheme == .dark ? "welcomebgDark" : "welcomebg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea(.all)
                VStack{
                    Image("welcome")
                        .resizable()
                        .scaledToFit()
                    VStack{
                        Text(languageManager.localizedString(forKey: "Make every minute\ncount."))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                            .fontWeight(.black)
                            .foregroundColor(Color.secon)
                        Text(languageManager.localizedString(forKey: "Monitor your attendance and stay consistent with your learning goals."))
                            .foregroundStyle(Color("Blac"))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    }
                    .multilineTextAlignment(.center)
                    Spacer()
                    HStack{
                        Spacer()
                        PrimaryButton(title: "login", isInfinity: false ,action: {
                            isLogin = true
                        })
                    }
                    .padding(.bottom, 102)
                }
            }
            .padding()
            .ignoresSafeArea(edges: .horizontal)
            .navigationDestination(isPresented: $isLogin){
                LoginView()
            }
            Spacer()
        }
    }
}

#Preview {
    WelcomeScreen()
        .environmentObject(LanguageManager.shared)
}
