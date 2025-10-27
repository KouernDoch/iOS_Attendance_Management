import Foundation
class VerifyOTPModel: Identifiable{
    var id: UUID = UUID()
    var otp: String
    init(otp: String) {
        self.otp = otp
    }
}
