import Foundation
import Combine

@MainActor
class VerifyOTPViewModel: ObservableObject{
    @Published var otp: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isVerified: Bool = false
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupValidation()
    }
    
    private func setupValidation() {
        $otp
            .dropFirst()
            .sink { [weak self] _ in
                self?.errorMessage = nil
                self?.isVerified = false
            }
            .store(in: &cancellables)
    }
    
    func verifyOTP() async {
        guard otp.count == 6 else {
            errorMessage = "Please enter a 6-digit OTP."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
//        try? await Task.sleep(nanoseconds: 1_000_000_000)
//        
//        if otp == "123456" {
//            isVerified = true
//        } else {
//            errorMessage = "Invalid OTP. Please try again."
//        }
//
        
        do{
            let email = UserDefaults.standard.value(forKey: "current_email")
            let respone = try await UserService.shared.verifyOPT(email: email as! String, otp: otp)
            if respone.status == "OK"{
                isVerified = true
            }
        }catch{
            errorMessage = "Invalid OPT."
        }
        isLoading = false
    }
}
