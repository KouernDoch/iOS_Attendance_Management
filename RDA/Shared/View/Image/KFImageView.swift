import SwiftUI
import Kingfisher

struct KFImageView: View {
    var imageUrl: String
    var size: CGFloat = 65
    var cornerRadius: CGFloat = .infinity
    var showShadow: Bool = false

    var body: some View {
        KFImage(URL(string: imageUrl))
            .placeholder {
                SkeletonView(shape: RoundedRectangle(cornerSize: CGSize(width: cornerRadius, height: cornerRadius)))
                    .frame(width: size, height: size)
            }
            .onFailure { error in
                print("Error loading image: \(error)")
            }
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .cornerRadius(cornerRadius)
            .clipped()
            .shadow(radius: showShadow ? 4 : 0)
    }
}
