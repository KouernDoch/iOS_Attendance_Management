import SwiftUI

struct Splash: View {
    @StateObject var languageManager = LanguageManager()
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        NavigationStack{
            ZStack{
                if colorScheme == .light{
                    Color.background.ignoresSafeArea(.all)
                }else{
                    Color.black.ignoresSafeArea(.all)
                }
                VStack(alignment: .center, spacing: 16){
                    Spacer()
                    HStack{
                        Image("AppIcon")
                            .resizable()
                            .scaledToFit()
                    }
                    .padding()
                    Spacer()
                    VStack{
                        Text("Attendance Record Dailly")
                            .foregroundStyle(Color.prime)
                            .font(.custom(languageManager.getEngilshFontBold(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
                            .padding(.horizontal)
                        ApplicationVersion()
                    }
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

struct ApplicationVersion: View {
    let appVersion: String
    let buildNumber: String
    
    init() {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            self.appVersion = version
        } else {
            self.appVersion = "N/A"
        }
        if let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            self.buildNumber = build
        } else {
            self.buildNumber = "N/A"
        }
    }
    
    var body: some View {
        VStack {
            Text(String(format: NSLocalizedString("version_label", comment: ""), appVersion))
        }
        .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .callout).pointSize))
    }
}
