import SwiftUI
import Kingfisher

struct KFImageView: View {
    var imageUrl: String
    var size: CGFloat = 65
    var cornerRadius: CGFloat = .infinity
    var showShadow: Bool = false
    
    private var validCornerRadius: CGFloat {
        cornerRadius == .infinity ? size / 2 : cornerRadius
    }

    var body: some View {
        KFImage(URL(string: imageUrl))
            .placeholder {
                SkeletonView(
                    shape: RoundedRectangle(cornerRadius: validCornerRadius)
                )
                .frame(width: size, height: size)
            }
            .onFailure { error in
                print("Error loading image: \(error)")
            }
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: validCornerRadius))
            .shadow(radius: showShadow ? 4 : 0)
    }
}
