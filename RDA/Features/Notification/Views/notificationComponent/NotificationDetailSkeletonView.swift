//
//  NotificationDetailSkeletonView.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//

import SwiftUI

struct NotificationDetailSkeletonView: View {
    var geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: 18) {
            // Profile header skeleton
            HStack {
                HStack {
                    // Avatar skeleton
                    SkeletonView(shape: Circle())
                        .frame(width: geometry.size.width * 0.13, height: geometry.size.width * 0.13)
                    
                    VStack(alignment: .leading, spacing: 5) {
                        // Name skeleton
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 150, height: 18)
                        
                        // Class skeleton
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 100, height: 12)
                    }
                }
                
                Spacer()
                
                // Status badge skeleton
                SkeletonView(shape: RoundedRectangle(cornerRadius: 8))
                    .frame(width: 80, height: 28)
            }
            .padding(.horizontal)
            
            Divider()
            
            // Information section skeleton
            VStack(alignment: .leading, spacing: 20) {
                // Title skeleton
                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                    .frame(width: 180, height: 20)
                    .padding(.bottom, 4)
                
                // Two date fields skeleton
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 80, height: 12)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 120, height: 16)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 80, height: 12)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 120, height: 16)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                }
                
                // Two more fields skeleton
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 80, height: 12)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 100, height: 16)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 80, height: 12)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: 100, height: 16)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                }
                
                // Single field skeleton
                VStack(alignment: .leading, spacing: 8) {
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 100, height: 12)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(height: 16)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(height: 16)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                        .frame(width: 200, height: 16)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(8)
            }
            .padding()
            .padding(.top, 20)
            .background(.whi)
            .cornerRadius(15)
        }
        .padding()
    }
}

