import SwiftUI

struct CreditAttendanceCardSkeleton: View {
    @Environment(\.colorScheme) var colorScheme
    var geo: GeometryProxy
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            VStack(alignment: .leading, spacing: 8) {
                SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                    .frame(width: 60, height: 12)
                SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                    .frame(width: 100, height: 14)
            }
            
            Rectangle()
                .fill(.gray.opacity(0.15))
                .frame(height: 1)
            
            GeometryReader { gaugeGeo in
                ZStack {
                    SkeletonView(shape: Circle())
                        .frame(width: geo.size.width * 0.33, height: geo.size.width * 0.33)
                    
                    VStack(spacing: 4) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 80, height: 12)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 100, height: 10)
                    }
                    .offset(y: 35)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(colorScheme == .dark ? Color.black : Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

