//
//  StudentAttendanceCardSkreleton.swift
//  RDA
//
//  Created by sovanara  on 18/11/25.
//

import SwiftUI


struct StudentAttendanceCardSkreleton: View {
    let geometry: GeometryProxy
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack {
            SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                .frame(width: geometry.size.width * 0.05, height: geometry.size.width * 0.3)
            VStack(alignment: .leading, spacing: 12) {
                
                
                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                    .frame(width: geometry.size.width * 0.3, height: 14)
                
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
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            )
        }
    }
        
}

#Preview {
    GeometryReader { geo in
        StudentAttendanceCardSkreleton(geometry: geo)
    }
}
