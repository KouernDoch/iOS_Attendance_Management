
import Foundation

@MainActor
class GetAllClassViewModel: ObservableObject{
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var getAllClassModel: GetAllClassModel?
    @Published var getAllClassModelPayload: [GetAllClassModelPayload]?
    @Published var generation: Generation?
    
    func fetchGetAllClass() async {
        do{
            isLoading = true
            let response = try await DashboardAdminService.shared.getAllClass()
            getAllClassModel = response
            
            if response.status == "OK" {
                getAllClassModelPayload = response.payload
                generation = response.payload.first?.generation
                isLoading = false
            }
        }catch{
            errorMessage = error.localizedDescription
            isLoading = false
        }
        isLoading = false
    }
}
