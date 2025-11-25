
import SwiftUI

struct SkeletonCardExtraActivity: View {
    var body: some View {
        VStack{
            HStack{
                VStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                }
                 Spacer()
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
                VStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 30)
                }
            }
        }
        .padding()
        .background(.whi)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        .frame(height: 200)
    }
}


#Preview {
    SkeletonCardRequestView()
}
