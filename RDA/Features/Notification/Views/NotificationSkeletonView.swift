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
                // Avatar Skeleton
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 6) {

                    HStack {
                        // User name placeholder
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 120, height: 12)

                        Spacer()

                        // Timestamp placeholder
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 60, height: 10)
                    }

                    // Description placeholder
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 10)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 200, height: 10)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }
}
