//
//  NotificationSkeletonView.swift
//  RDA
//
//  Created by MacBook on 11/16/25.
//
import SwiftUI

struct NotificationSkeletonView: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ForEach(0..<10){ _ in
            HStack {
                // Avatar Skeleton with animation
                SkeletonView(shape: Circle())
                    .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 6) {

                    HStack {
                        // User name placeholder with animation
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 120, height: 12)

                        Spacer()

                        // Timestamp placeholder with animation
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 60, height: 10)
                    }

                    // Description placeholder with animation
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(height: 10)

                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 200, height: 10)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }
}
struct NotificationSkeletonLoadMoreView: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ForEach(0..<2){ _ in
            HStack {
                // Avatar Skeleton with animation
                SkeletonView(shape: Circle())
                    .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 6) {

                    HStack {
                        // User name placeholder with animation
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 120, height: 12)

                        Spacer()

                        // Timestamp placeholder with animation
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 60, height: 10)
                    }

                    // Description placeholder with animation
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(height: 10)

                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 200, height: 10)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }
}
