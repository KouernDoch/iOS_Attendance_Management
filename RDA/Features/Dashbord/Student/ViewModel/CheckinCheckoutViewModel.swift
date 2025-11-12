import Foundation

@MainActor
class CheckinCheckoutViewModel: ObservableObject{
    @Published var checkinCheckoutResponse: CheckinCheckoutModel?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func checkin() async{
        do{
            isLoading = true
            let response = try await DashboardService.shared.checkin()
            checkinCheckoutResponse = response
        }catch{
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    func checkout() async{
        do{
            isLoading = true
            let response = try await DashboardService.shared.checkout()
            checkinCheckoutResponse = response
        }catch{
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
