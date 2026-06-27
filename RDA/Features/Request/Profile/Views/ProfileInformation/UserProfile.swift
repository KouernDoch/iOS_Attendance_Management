import SwiftUI
import Kingfisher
struct UserProfile: View {
    var imageUrl: String
    @Binding var choosingPhoto: Bool
    var body: some View {
        ZStack{
            KFImageView(imageUrl: imageUrl)
                .overlay{
                    RoundedRectangle(cornerRadius: 100)
                        .stroke(Color.whi, lineWidth: 2)
                }
//            VStack{
//                Image(systemName: "camera")
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 12, height: 12)
//                    .foregroundStyle(Color.black)
//                    .onTapGesture {
//                        choosingPhoto = true
//                    }
//            }
//            .padding(5)
//            .background(Color.white)
//            .cornerRadius(.infinity)
//            .offset(x: 22, y: 22)
        }
    }
}
#Preview{
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
