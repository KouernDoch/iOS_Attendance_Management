//
//  ScheduleSkeletonCard.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct ScheduleSkeletonCard : View {
    var body: some View {
        GeometryReader { geometry in
            HStack {
                SkeletonView(shape: Rectangle())
                    .frame(width: 5)
                    .cornerRadius(3)
                    .padding()
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)

                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)

                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)

                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)

                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)

                                    SkeletonView(shape: Rectangle())
                                        .frame(width: geometry.size.width*0.2, height: geometry.size.height*0.1)
                                        .cornerRadius(10)

                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
            }
            .overlay {
                SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
            }
            .cornerRadius(12)
        }
        .frame(height: 120)
    }
}
