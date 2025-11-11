import SwiftUI
struct ProfileContent: View {
    @StateObject var adminProfileViewModel = ProfileAdminViewModel()
    var role: UserRoles
    var body: some View {
        VStack(alignment: .leading) {
            let user = adminProfileViewModel.user
            if adminProfileViewModel.isLoading {
                ProfileContentSkeleton()
            } else if let error = adminProfileViewModel.errorMessage {
                ErrorMessage(message: error)
            } else if user != nil {
                VStack{
                    ProfileInformation(
                        role: role,
                        imageUrl: user?.userInfo?.imageURL ?? "",
                        name: user?.fullName ?? "",
                        email: user!.email ?? ""
                    )
                }
                .padding()
                .background(Color.whi)
                .cornerRadius(12)
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                }
            }
        }
        .task {
            await adminProfileViewModel.loadAdminProfile()
        }
    }
}
#Preview{
    ProfileContentSkeleton()
        .environmentObject(LanguageManager.shared)
}
struct ProfileContentSkeleton: View {
    var body: some View {
        VStack(spacing: 16){
            HStack{
                SkeletonView(shape: Circle())
                    .frame(height: 65)
                VStack{
                    HStack{
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                            .frame(height: 30)
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                            .frame(width: 130, height: 30)
                    }
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(height: 12)
                }
            }
            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                .frame(height: 100)
        }
        .padding()
        .frame(maxHeight: 220)
        .background(.whi)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
        }
    }
}
