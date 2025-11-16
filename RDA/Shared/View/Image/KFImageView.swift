import SwiftUI
import Kingfisher

struct KFImageView: View {
    var imageUrl: String
    var size: CGFloat = 65
    var cornerRadius: CGFloat = .infinity
    var showShadow: Bool = false
    
    private var clampedSize: CGFloat {
        guard size.isFinite && size > 0 else { return 65 }
        return size
    }
    
    private var validCornerRadius: CGFloat {
        cornerRadius == .infinity ? clampedSize / 2 : cornerRadius
    }

    var body: some View {
        KFImage(URL(string: imageUrl))
            .placeholder {
                SkeletonView(
                    shape: RoundedRectangle(cornerRadius: validCornerRadius)
                )
                .frame(width: clampedSize, height: clampedSize)
            }
            .onFailure { error in
                print("Error loading image: \(error)")
            }
            .resizable()
            .scaledToFill()
            .frame(width: clampedSize, height: clampedSize)
            .clipShape(RoundedRectangle(cornerRadius: validCornerRadius))
            .shadow(radius: showShadow ? 4 : 0)
    }
}
