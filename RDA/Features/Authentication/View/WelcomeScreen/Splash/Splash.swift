import SwiftUI

struct Splash: View {
    @StateObject var languageManager = LanguageManager()
    var body: some View {
        NavigationStack{
            ZStack{
                Color.secon.ignoresSafeArea(.all)
                VStack(alignment: .center, spacing: 16){
                    HStack{
                        Image("AppIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120)
                    }
                    Text("Attendance Record Dailly")
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
                        .bold()
                        .padding(.horizontal)
                    
                }
            }
        }
    }
}
#Preview {
    Splash()
        .environmentObject(LanguageManager.shared)
}
