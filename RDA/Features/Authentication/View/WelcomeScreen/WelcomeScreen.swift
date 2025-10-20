
import SwiftUI

struct WelcomeScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationStack{
            GeometryReader { geo in
                ZStack{
                    Image(colorScheme == .dark ? "welcomebgDark" : "welcomebg")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea(.all)
                    VStack{
                        //                Spacer()
                        
                        Image("welcome")
                            .resizable()
                            .scaledToFit()
                            .frame(width: geo.size.width * 0.9)
                            .padding(.top, geo.size.width * 0.15)
                        
                        Spacer()
                        
                        VStack{
                            Text(languageManager.localizedString(forKey: "Make every minute\ncount."))
                                .font(.system(size: geo.size.width * 0.09, weight: .bold))
                                .multilineTextAlignment(.center)
                                .foregroundColor(Color.secon)
                                .padding(.bottom, geo.size.width * 0.03)
                            
                            Text(languageManager.localizedString(forKey: "Monitor your attendance and stay consistent with your learning goals."))
                                .foregroundStyle(Color("Blac"))
                                .font(.system(size: geo.size.width * 0.04))
                                .fontWeight(.light)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.black.opacity(0.7))
                                .padding(.horizontal, geo.size.width * 0.09)
                        }
                        .padding(.bottom, geo.size.width * 0.2)
                        
                        HStack{
                            Spacer()
                            NavigationLink(destination: LoginView(), label: {
                                Text(languageManager.localizedString(forKey: "Login"))
                                    .font(.custom(languageManager.getFont(),
                                                  size: geo.size.width * 0.05))
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: geo.size.width * 0.3)
                                    .padding()
                                    .background(Color.prime)
                                    .cornerRadius(geo.size.width * 0.03)
                                    .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 5)
                                
                            })
                            .padding(.horizontal, geo.size.width * 0.09)
                            .padding(.bottom, geo.size.width * 0.4)
                        }
                    }
                    .frame(width: geo.size.width)
                    .ignoresSafeArea(edges: .top)
                }
            }
        }
    }
}

#Preview {
    WelcomeScreen()
        .environmentObject(LanguageManager.shared)
}
