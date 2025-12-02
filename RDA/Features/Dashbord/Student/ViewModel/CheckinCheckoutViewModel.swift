import Foundation

@MainActor
class CheckinCheckoutViewModel: ObservableObject{
    @Published var checkinCheckoutResponse: CheckinCheckoutModel?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isSuccess: Bool = false
    
    private var loadTask: Task<Void, Never>?
    
    func checkin() async{
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            errorMessage = nil
//            checkinCheckoutResponse = nil
            do{
                isLoading = true
                let response = try await DashboardService.shared.checkin()
                checkinCheckoutResponse = response
                
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
                    isSuccess = true
                    // Cancel check-in reminder since user has already checked in
                    LocalNotificationManager.shared.cancelCheckInNotifications()
                    NativeAlertManager.shared.showSuccess(title: "Success", message: "You have checkin successfully.")
            }catch{
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
                isSuccess = false
                errorMessage = error.localizedDescription
                NativeAlertManager.shared.showError(
                    title: "Error!",
                    message: error.localizedDescription
                )
            }
            isLoading = false
        }
        await loadTask?.value
    }
    
    func checkout() async{
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            errorMessage = nil
            //            checkinCheckoutResponse = nil
            do{
                isLoading = true
                let response = try await DashboardService.shared.checkout()
                checkinCheckoutResponse = response
                
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
                isSuccess = true
                // Cancel check-out reminder since user has already checked out
                LocalNotificationManager.shared.cancelCheckOutNotifications()
                NativeAlertManager.shared.showSuccess(title: "Success", message: "You have checkout successfully.")
                
            }catch{
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
                isLoading = true
                errorMessage = error.localizedDescription
                NativeAlertManager.shared.showError(
                    title: "Error!",
                    message: error.localizedDescription
                )
            }
            isLoading = false
        }
        await loadTask?.value
    }
    
    func getAttendanceToday() async{
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            errorMessage = nil
            checkinCheckoutResponse = nil
            
            do{
                isLoading = true
                let response = try await DashboardService.shared.getAttendanceToday()
                checkinCheckoutResponse = response
                
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                
            }catch {
                guard !Task.isCancelled else{
                    isLoading = false
                    return
                }
                isLoading = false
                print(
                    "error getting attendance for today:\(String(describing: errorMessage))"
                )
            }
            isLoading = false
        }
        await loadTask?.value
    }
}
