import Foundation
import Combine

@MainActor
class ForgotPasswordViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var forgotPasswordResponse: ForgotPasswordModel?
    @Published var isSentOPT = false
    @Published var email = ""
    @Published var isValidEmail = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    init() {
        setupValidation()
    }

    private func setupValidation() {
        $email
            .debounce(for: 0.3, scheduler: RunLoop.main)
            .map { email in
                let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
                return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
            }
            .sink { [weak self] isValid in
                self?.isValidEmail = isValid
                self?.errorMessage = isValid ? nil : "Invalid email format"
            }
            .store(in: &cancellables)
    }

    func forgotPassword() async {
        guard isValidEmail else {
            errorMessage = "Please enter a valid email."
            return
        }
        isLoading = true
        errorMessage = nil
        isSentOPT = false

        let mockResponse = ForgotPasswordModel(
            message: "OTP has been sent to your email.",
            status: "OK",
            requestedTime: "Wednesday, 22 October 2025 20:03:00"
        )

        // simulate delay
        try? await Task.sleep(nanoseconds: 2_000_000_000)

        Just(mockResponse)
            .delay(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink(receiveCompletion: { _ in },
                  receiveValue: { [weak self] response in
                self?.isLoading = false
                if response.status == "OK" {
                    self?.isSentOPT = true
                } else {
                    self?.errorMessage = response.message
                }
            })
            .store(in: &cancellables)
    }
}
