//
//  InstructorCardSkeleton.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct InstructorCardSkeleton: View {
    var body: some View {
        HStack(spacing: 15) {
            SkeletonView(shape: Circle())
                .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 5) {
                // Name
                SkeletonView(shape: Rectangle())
                    .frame(width: 120, height: 16)
                    .cornerRadius(4)
                
                // Email
                SkeletonView(shape: Rectangle())
                    .frame(width: 150, height: 14)
                    .cornerRadius(4)
                
                // Optional university
                SkeletonView(shape: Rectangle())
                    .frame(width: 100, height: 12)
                    .cornerRadius(4)
            }
            
            Spacer()
        }
    }
}
