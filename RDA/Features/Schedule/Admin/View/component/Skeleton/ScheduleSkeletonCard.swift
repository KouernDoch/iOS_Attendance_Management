//
//  ScheduleSkeletonCard.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct ScheduleSkeletonCard: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 0) {

            // Accent bar
            SkeletonView(shape: RoundedRectangle(cornerRadius: 3))
                .frame(width: 4)
                .padding(.vertical, 12)
                .padding(.leading, 12)

            VStack(alignment: .leading, spacing: 10) {

                // ── Row 1: avatar + name + status badge ──
                HStack(alignment: .center, spacing: 8) {
                    SkeletonView(shape: Circle())
                        .frame(width: 32, height: 32)

                    VStack(alignment: .leading, spacing: 4) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 110, height: 13)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 60, height: 10)
                    }

                    Spacer()

                    SkeletonView(shape: Capsule())
                        .frame(width: 76, height: 24)
                }

                Divider().opacity(0.4)

                // ── Row 2: time chips (half / dashed / half) ──
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 48, height: 10)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 56, height: 13)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.trailing, 8)

                    SkeletonView(shape: Rectangle())
                        .frame(width: 1, height: 44)
                        .opacity(0.35)

                    VStack(alignment: .leading, spacing: 4) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 40, height: 10)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 56, height: 13)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 8)
                }
                .frame(minHeight: 44)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark
                      ? Color(white: 0.11)
                      : Color(UIColor.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gray.opacity(colorScheme == .dark ? 0.18 : 0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.04), radius: 6, x: 0, y: 3)
    }
}
