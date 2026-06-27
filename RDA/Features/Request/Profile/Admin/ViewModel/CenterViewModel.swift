import Foundation
import CoreLocation
import MapKit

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
    func getCurrentCenter() async {
        do {
            isLoading = true
            let res = try await CenterService.shared.getCurrentCenter()
            response = res
            
            if res.status == "OK" {
                print("Get current location success")
                if let payload = res.payload {
                    RealTimeSchoolTracker.shared.updateSchoolLocation(
                        to: CLLocationCoordinate2D(
                            latitude: payload.latitude ?? 0.00,
                            longitude: payload.longitude ?? 0.00
                        ),
                        radius: Double(payload.radius) ?? 0.00
                    )
                }
                isLoading = false
            }
        } catch {
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Error", message: error.localizedDescription)
        }
        isLoading = false
    }
}
