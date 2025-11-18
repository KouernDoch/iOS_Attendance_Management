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
        HStack {
            SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                .frame(width: geometry.size.width * 0.04, height: geometry.size.width * 0.435)
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    SkeletonView(shape: Circle())
                        .frame(width: geometry.size.width * 0.12, height: geometry.size.width * 0.12)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: geometry.size.width * 0.28, height: 16)
                        
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: geometry.size.width * 0.25, height: 12)
                    }
                    
                    Spacer()
                    
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: geometry.size.width * 0.2, height: 14)
                }
                
                Divider()
                
                HStack(spacing: 20) {
                    HStack {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                            .frame(width: 40, height: 35)
                        VStack(alignment: .leading, spacing: 6) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 70, height: 16)
                            
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 80, height: 16)
                        }
                    }
                    
                    Spacer()
                    
                    HStack {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                            .frame(width: 40, height: 35)
                        VStack(alignment: .leading, spacing: 6) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 70, height: 16)
                            
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 80, height: 16)
                        }
                    }
                }
                .padding(.vertical)
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
        .padding(.horizontal)
    }
}

#Preview {
    GeometryReader { geo in
        SkeletonAttendanceCard(geometry: geo)
    }
}
