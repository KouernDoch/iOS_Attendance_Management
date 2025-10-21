import SwiftUI
import Combine
class ChangePasswordViewModel: ObservableObject {
    @Published var changePasswordResponse: ChangePasswordModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    private var cacellables = Set<AnyCancellable>()
    
    func ChangePassword(oldPassword: String, newPassword: String){
        isLoading = true
        errorMessage = nil
        let mockResponse = ChangePasswordModel(
            message: "Change password successfully.",
            status: "OK",
            requestedTime: "Tuesday, 21 October 2025 19:25:13"
        )
        // delay
        Just(mockResponse)
            .delay(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink{
                [weak self] response in
                self?.isLoading = false
                self?.changePasswordResponse = response
            }
            .store(in: &cacellables)
    }
}
