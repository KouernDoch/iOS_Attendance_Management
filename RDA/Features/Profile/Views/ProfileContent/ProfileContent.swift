import SwiftUI
struct ProfileContent: View {
    @EnvironmentObject var adminProfileViewModel: ProfileAdminViewModel
    var role: UserRoles
    @Environment(\.colorScheme) var colorScheme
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
                        email: user!.email ?? "",
                        user: adminProfileViewModel.user?.userInfo
                    )
                    .environmentObject(adminProfileViewModel)
                }
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                }
                .background(colorScheme == .dark ? Color.clear : Color.white)
                .cornerRadius(16)
            }
        }
    }
}
#Preview{
    ProfileContentSkeleton()
        .environmentObject(LanguageManager.shared)
}
struct ProfileContentSkeleton: View {
    @Environment(\.colorScheme) var colorScheme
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
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
    }
}
