import SwiftUI
import Kingfisher
struct UserProfile: View {
    @Binding var imageUrl: String
    @Binding var choosingPhoto: Bool
    var body: some View {
        ZStack{
            KFImageView(imageUrl: imageUrl)
            VStack{
                Button(action: {
                    choosingPhoto = true
                }, label: {
                    Image(systemName: "camera")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(Color.black)
                })
            }
            .padding(5)
            .background(Color.white)
            .cornerRadius(.infinity)
            .offset(x: 22, y: 22)
        }
    }
}
#Preview{
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
