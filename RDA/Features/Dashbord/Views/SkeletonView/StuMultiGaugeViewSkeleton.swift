import SwiftUI
struct StuMultiGaugeViewSkeleton: View {
    var geo: GeometryProxy
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.whi)
                .frame(height: geo.size.width * 0.31)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            HStack(spacing: 16){
                SkeletonView(shape: RoundedRectangle(cornerRadius: 100))
                    .frame(width: geo.size.width * 0.26, height: geo.size.width * 0.26)
                SkeletonView(shape: RoundedRectangle(cornerRadius: 100))
                    .frame(width: geo.size.width * 0.26, height: geo.size.width * 0.26)
                SkeletonView(shape: RoundedRectangle(cornerRadius: 100))
                    .frame(width: geo.size.width * 0.26, height: geo.size.width * 0.26)
            }
        }
        .cornerRadius(20)
    }
}
