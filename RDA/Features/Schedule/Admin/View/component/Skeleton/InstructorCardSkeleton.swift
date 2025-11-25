//
//  InstructorCardSkeleton'.swift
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
        }
        
        VStack(alignment: .leading, spacing: 5) {
            SkeletonView(shape: Rectangle())
                .frame(width: 40, height: 10)
            
            SkeletonView(shape: Rectangle())
                .frame(width: 40, height: 10)
        }
    }
}
