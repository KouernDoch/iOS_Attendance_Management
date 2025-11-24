import Foundation

@MainActor
class ProfileAdminViewModel: ObservableObject {
    @Published var user: AdminProfilepayload?
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    @Published var hasLoad: Bool = false
    
    private var loadTask: Task<Void, Never>?
    
    func fethcLoadProfile() async{
        guard !hasLoad else {
            return
        }
        hasLoad = true
        await loadAdminProfile()
    }
    
    func loadAdminProfile() async {
        loadTask?.cancel()
        
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            user = nil
            
            do {
                async let profileTask = UserService.shared.loadAdminProfile()
                async let delayTask: () = Task.sleep(nanoseconds: 1_000_000_000)
                
                let (response, _) = try await (profileTask, delayTask)
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                if response.status == "OK" {
                    user = response.payload
                    errorMessage = nil
                } else {
                    errorMessage = response.message ?? "Failed to load profile"
                }
            } catch {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                errorMessage = error.localizedDescription
            }
            
            isLoading = false
        }
        
        await loadTask?.value
    }
    func cancelLoading() {
        loadTask?.cancel()
        isLoading = false
    }
}
