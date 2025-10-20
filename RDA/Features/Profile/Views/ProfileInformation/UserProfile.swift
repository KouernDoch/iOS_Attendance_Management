import SwiftUI
import Kingfisher
struct UserProfile: View {
    @Binding var imageUrl: String
    var body: some View {
        ZStack{
            KFImageView(imageUrl: imageUrl)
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
    ProfileAdminView()
        .environmentObject(LanguageManager.shared)
}
