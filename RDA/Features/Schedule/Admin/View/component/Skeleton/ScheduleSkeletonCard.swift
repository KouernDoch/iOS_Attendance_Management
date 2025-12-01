//
//  ScheduleSkeletonCard.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct ScheduleSkeletonCard : View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 0) {
            // Left colored bar
            SkeletonView(shape: Rectangle())
                .frame(width: 5)
                .cornerRadius(3)
                .padding()
            
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    // First column (Name, Start From)
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 50, height: 12)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 80, height: 14)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 60, height: 12)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 70, height: 14)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Second column (Shift, End At)
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 40, height: 12)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 70, height: 14)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 50, height: 12)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 70, height: 14)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Third column (Type, Duration)
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 40, height: 12)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 60, height: 14)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 60, height: 12)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                .frame(width: 70, height: 14)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal)
        }
        .background(
            (colorScheme == .light ? Color.white : Color.white.opacity(0.05))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    (colorScheme == .light ? Color.clear : Color.gray.opacity(0.5)),
                    lineWidth: 1
                )
        }
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        .frame(height: 120)
    }
}
