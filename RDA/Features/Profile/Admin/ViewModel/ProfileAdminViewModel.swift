import Foundation

class ProfileAdminViewModel: ObservableObject{
    @Published var user: AdminProfilepayload?
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    func loadAdminProfile() async{
        isLoading = true
        do {
            
        }
    }
}
