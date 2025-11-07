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
            .dropFirst()
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .removeDuplicates()
            .map { email -> Bool in
                guard !email.isEmpty else { return true } // not error when empty
                let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
                return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
            }
            .sink { [weak self] isValid in
                guard let self = self else { return }
                self.isValidEmail = isValid
                // only show error if user has typed something
                if !self.email.isEmpty {
                    self.errorMessage = isValid ? nil : "Invalid email format"
                } else {
                    self.errorMessage = nil
                }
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
                
        do{
            let respone = try await UserService.shared.forgotPassword(email: email)
            print(respone.message)
            if respone.status == "OK"{
                self.isSentOPT = true
                isLoading = false
            }
        }catch{
            errorMessage = error.localizedDescription
        }

//        Just(mockResponse)
//            .delay(for: .seconds(2), scheduler: DispatchQueue.main)
//            .sink(receiveCompletion: { _ in },
//                  receiveValue: { [weak self] response in
//                self?.isLoading = false
//                if response.status == "OK" {
//                    self?.isSentOPT = true
//                } else {
//                    self?.errorMessage = response.message
//                }
//            })
//            .store(in: &cancellables)
    }
}
