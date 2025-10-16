import SwiftUI
import Kingfisher
struct UserProfile: View {
    @Binding var imageUrl: String
    var body: some View {
        ZStack{
            KFImage(URL(string: imageUrl))
                .placeholder {
                    ProgressView()
                }
                .onFailure { error in
                    print("Error loading image: \(error)")
                }
                .resizable()
                .scaledToFill()
                .frame(width: 65, height: 65)
                .cornerRadius(.infinity)
            VStack{
                Image(systemName: "camera")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 12, height: 12)
                    .foregroundStyle(Color.black)
            }
            .padding(5)
            .background(Color.white)
            .cornerRadius(.infinity)
            .offset(x: 22, y: 22)
        }
    }
}
#Preview{
    ProfileView()
        .environmentObject(LanguageManager.shared)
}
