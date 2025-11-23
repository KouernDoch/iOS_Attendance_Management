import Foundation
@MainActor
class CenterViewModel: ObservableObject{
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
        
    @Published var response: CenterResponse?
    func createCenter(centerName: String, centerAddress: String, longitude: Double, latitude: Double, radius: Int) async {
        do{
            isLoading = true
            let request = CenterRequest(centerName: centerName, centerAddress: centerAddress, longitude: longitude, latitude: latitude, radius: radius)
            let _ = try await CenterService.shared.createCenter(request: request)
            NativeAlertManager.shared.showSuccess(title: "Success", message: "Create new center success")
            isLoading = false
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't create new center", message: error.localizedDescription)
            isLoading = false
        }
        isLoading = false
    }
}
