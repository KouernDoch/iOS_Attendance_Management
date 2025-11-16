import Foundation

@MainActor
class ProfileAdminViewModel: ObservableObject {
    @Published var user: AdminProfilepayload?
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private var loadTask: Task<Void, Never>?
    
    func loadAdminProfile() async {
        loadTask?.cancel()
        
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            
            do {
                let response = try await UserService.shared.loadAdminProfile()
                
                guard !Task.isCancelled else { return }
                
                if response.status == "OK" {
                    user = response.payload
                } else {
                    errorMessage = "Failed to load profile"
                }
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
            }
            
            isLoading = false
        }
        
        await loadTask?.value
    }
}
