//
//  .swift
//  RDA
//
//  Created by sovanara  on 16/11/25.
//
import SwiftUI


struct SkeletonAttendanceCard: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing : 0) {
                SkeletonView(shape: RoundedRectangle(cornerRadius: 0))
                    .frame(width: 10)
                    .cornerRadius(3, corners: [.topLeft, .bottomLeft])
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        HStack {
                            SkeletonView(shape: Circle())
                                .frame(width:  geometry.size.width * 0.13)
                            
                            VStack(alignment: .leading, spacing: 5) {
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                    .frame(width: geometry.size.width * 0.3,height: geometry.size.height*0.06)
                                
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                    .frame(width: geometry.size.width * 0.2,height: geometry.size.height*0.06)
                                
                            }
                        }
                        Spacer()
                        
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                            .frame(width: geometry.size.width * 0.23,height: geometry.size.height*0.06)
                    }
                    .padding(.bottom,10)
                    
                    HStack(spacing: 12) {
                        HStack {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                                .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                            VStack(alignment: .leading, spacing: 5) {
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                    .frame(width: geometry.size.width * 0.13,height: geometry.size.height*0.06)
                                
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                    .frame(width: geometry.size.width * 0.19,height: geometry.size.height*0.06)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        
                        HStack {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 15))
                                .frame(width:geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                            VStack(alignment: .leading, spacing: 5) {
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                    .frame(width: geometry.size.width * 0.13,height: geometry.size.height*0.06)
                                
                                SkeletonView(shape: RoundedRectangle(cornerRadius: 4))
                                    .frame(width: geometry.size.width * 0.19,height: geometry.size.height*0.06)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 5)
                }
                .padding(.horizontal)
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
        }
        .frame(height: 155)
    }
}

#Preview {
    SkeletonAttendanceCard()
}
