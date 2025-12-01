import SwiftUI

struct StaffMultiGaugeViewSkeleton: View {
    var geo: GeometryProxy
    
    var body: some View {
        HStack(spacing: 20) {
            SkeletonView(shape: Circle())
                .frame(width: geo.size.width * 0.26, height: geo.size.width * 0.26)
            SkeletonView(shape: Circle())
                .frame(width: geo.size.width * 0.26, height: geo.size.width * 0.26)
            SkeletonView(shape: Circle())
                .frame(width: geo.size.width * 0.26, height: geo.size.width * 0.26)
        }
        .frame(height: geo.size.width * 0.25)
        .padding()
        .background(Color.whi)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

