import SwiftUI
struct ProfileContent: View {
    @StateObject var adminProfileViewModel = ProfileAdminViewModel()
    var role: UserRoles
    var body: some View {
        VStack(alignment: .leading) {
            let user = adminProfileViewModel.user
            if adminProfileViewModel.isLoading {
                ProgressView("Loading...")
            } else if let error = adminProfileViewModel.errorMessage {
                ErrorMessage(message: error)
            } else if user != nil {
                VStack{
                    ProfileInformation(
                        role: role,
                        imageUrl: user?.userInfo.imageURL ?? "",
                        name: user?.fullName ?? "",
                        email: user!.email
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
