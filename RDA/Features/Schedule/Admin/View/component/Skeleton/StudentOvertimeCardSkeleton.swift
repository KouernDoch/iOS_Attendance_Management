//
//  StudentOvertimeCardSkeleton.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct StudentOvertimeCardSkeleton: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            HStack(spacing: 15) {
                SkeletonView(shape: Circle())
                    .frame(width: 60, height: 60)
                
                VStack(alignment: .leading, spacing: 8) {
                    // Name
                    SkeletonView(shape: Rectangle())
                        .frame(width: 120, height: 16)
                        .cornerRadius(4)
                    
                    // Email
                    SkeletonView(shape: Rectangle())
                        .frame(width: 150, height: 14)
                        .cornerRadius(4)
                    
                    // Time range
                    SkeletonView(shape: Rectangle())
                        .frame(width: 100, height: 12)
                        .cornerRadius(4)
                    
                    // Optional objective section
                    VStack(alignment: .leading, spacing: 3) {
                        SkeletonView(shape: Rectangle())
                            .frame(width: 60, height: 12)
                            .cornerRadius(4)
                        SkeletonView(shape: Rectangle())
                            .frame(width: 180, height: 12)
                            .cornerRadius(4)
                    }
                    
                    // Duration (aligned to right)
                    HStack {
                        Spacer()
                        SkeletonView(shape: Rectangle())
                            .frame(width: 80, height: 12)
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
            }
            
            // Status badge skeleton
            SkeletonView(shape: RoundedRectangle(cornerRadius: 8))
                .frame(width: 60, height: 20)
        }
    }
}

