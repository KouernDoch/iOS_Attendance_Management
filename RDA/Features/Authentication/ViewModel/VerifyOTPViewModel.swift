import Foundation
class VerifyOTPViewModel: ObservableObject{
    @Published var otp: String = ""
    
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isVerified: Bool = false
    
    func verifyOTP() async {
        if let error = OTPValidator.validate(otp) {
            errorMessage = error
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2s delay
            
            if otp == "123456" {
                isVerified = true
            } else {
                throw URLError(.badServerResponse)
            }
            
        } catch {
            errorMessage = "Invalid OTP. Please try again."
        }
        
        isLoading = false
    }
}

import Foundation

struct OTPValidator {
    static func validate(_ otp: String, length: Int = 6) -> String? {
        if otp.isEmpty {
            return "Please enter the OTP."
        }
        if otp.count < length {
            return "OTP must be \(length) digits."
        }
        if !otp.allSatisfy({ $0.isNumber }) {
            return "OTP should contain only numbers."
        }
        return nil
    }
}
