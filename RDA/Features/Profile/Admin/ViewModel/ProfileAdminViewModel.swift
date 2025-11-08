import Foundation

@MainActor
class ProfileAdminViewModel: ObservableObject{
    @Published var user: AdminProfilepayload?
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    func loadAdminProfile() async{
        isLoading = true
        errorMessage = nil
        do {
            let response = try await UserService.shared.loadAdminProfile()
            if response.status == "OK"{
                user = response.payload
                print(user?.userInfo.imageURL as Any)
                isLoading = false
            }
        }catch{
            isLoading = false
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
