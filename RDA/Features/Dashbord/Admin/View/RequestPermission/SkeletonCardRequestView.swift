

import SwiftUI

struct SkeletonCardRequestView: View {
    var body: some View {
        VStack{
            HStack{
                SkeletonView(shape: Circle())
                    .frame(height: 62)
                VStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                }
                SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                    .frame(height: 60)
            }
            
            Rectangle()
                .fill(.gray.opacity(0.15))
                .frame(height: 3)

            HStack{
                VStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                }
                VStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}


#Preview {
    SkeletonCardRequestView()
}
