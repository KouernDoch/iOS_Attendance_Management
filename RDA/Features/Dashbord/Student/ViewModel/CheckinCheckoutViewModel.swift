import Foundation

@MainActor
class CheckinCheckoutViewModel: ObservableObject{
    @Published var checkinCheckoutResponse: CheckinCheckoutModel?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isSuccess: Bool = false
    
    func checkin() async{
        do{
            isLoading = true
            let response = try await DashboardService.shared.checkin()
            checkinCheckoutResponse = response
            if response.status == "CREATED"{
                isSuccess = true
            }
        }catch{
            isSuccess = false
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(
                title: "Error!",
                message: error.localizedDescription
            )
        }
        isLoading = false
    }
    func checkout() async{
        do{
            isLoading = true
            let response = try await DashboardService.shared.checkout()
            checkinCheckoutResponse = response
        }catch{
            isLoading = true
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(
                title: "Error!",
                message: error.localizedDescription
            )
        }
        isLoading = false
    }
    
    func getAttendanceToday() async{
        do{
            let response = try await DashboardService.shared.getAttendanceToday()
            checkinCheckoutResponse = response
        }catch {
            errorMessage = error.localizedDescription
            print(
                "error getting attendance for today:\(String(describing: errorMessage))"
            )
        }
    }
}
