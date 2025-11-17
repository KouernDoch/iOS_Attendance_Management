//
//  .swift
//  RDA
//
//  Created by sovanara  on 16/11/25.
//
import SwiftUI


struct SkeletonAttendanceCard: View {
    let geometry: GeometryProxy
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                SkeletonView(shape: Circle())
                    .frame(width: geometry.size.width * 0.12, height: geometry.size.width * 0.12)
                
                VStack(alignment: .leading, spacing: 6) {
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: geometry.size.width * 0.4, height: 16)
                    
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: geometry.size.width * 0.3, height: 12)
                }
                
                Spacer()
                
                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                    .frame(width: geometry.size.width * 0.2, height: 14)
            }
            
            Divider()
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 60, height: 12)
                    
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 50, height: 16)
                    
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 8))
                        .frame(width: 70, height: 20)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 6) {
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 60, height: 12)
                    
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 50, height: 16)
                    
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 8))
                        .frame(width: 70, height: 20)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
}
