import SwiftUI
struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @StateObject var languageManager = LanguageManager()
    @Environment(\.colorScheme) var  colorScheme: ColorScheme
    @State var showingAlert: Bool = false
    @State var isHide: Bool = true
    var body: some View {
        NavigationStack{
            ZStack{
                Image(colorScheme == .dark ? "loginbackground_dark" : "loginbackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea(.all)
                VStack(spacing: 16) {
                    LoginHeader()
                    VStack(alignment: .leading, spacing: 12){
                        TextField("Device ID", text: $viewModel.deviceID)
                        TextField("FCM Token", text: $viewModel.fcmToken)
                        
                        // Email field
                        TextFieldEmail(value: $viewModel.email)
                            .overlay{
                                if !viewModel.isValidEmail && !viewModel.email.isEmpty {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.error.opacity(0.3), lineWidth: 1)
                                } else {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.clear, lineWidth: 1)
                                }
                            }
                        if !viewModel.isValidEmail && !viewModel.email.isEmpty {
                            if let error = viewModel.emailError{
                                ErrorMessage(message: error)
                            }
                        }
                        // Password field
                        PasswordHide(isHide: $isHide, password: $viewModel.password)
                            .overlay{
                                if !viewModel.isValidPassword && !viewModel.password.isEmpty {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.error.opacity(0.3), lineWidth: 1)
                                } else {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.clear, lineWidth: 1)
                                }
                            }
                        if !viewModel.isValidPassword && !viewModel.password.isEmpty {
                            if let error = viewModel.passwordError{
                                ErrorMessage(message: error)
                            }
                        }
                    }
                    HStack{
                        Spacer()
                        NavigationLink(destination: {
                            ForgotPassword()
                        }, label: {
                            Text(languageManager.localizedString(forKey:  "forgot_password") + "?")
                        })
                        .buttonStyle(CustomButtonStyle())
                    }
                    PrimaryButton(title: viewModel.isLoading ? "loading..." : "login", backgroundColor: viewModel.isFormValid && !viewModel.isLoading ? Color.prime : Color.prime.opacity(0.4), action: {
                        Task {
                            await viewModel.login()
                        }
                    })
                    .foregroundStyle(Color.white)
                    .cornerRadius(12)
                    .disabled(isDisable)
                    .opacity(isDisable ? 0.5 : 1)
                    // Show login instructions
                    VStack(spacing: 4) {
                        Text("Test Login Credentials:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("admin@gmail.com / Admin123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("student@gmail.com / Student123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("staff@gmail.com / Staff123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                    
//                    if let token = {
                        Text("Token \(viewModel.getUserRole() )")
//                    }
                }
                .padding(.horizontal)
            }
            .navigationBarBackButtonHidden(true)
            .alert(isPresented: $showingAlert) {
                Alert(title: Text("Login Error"), message: Text(viewModel.errorMessage ?? ""), dismissButton: .default(Text("OK")))
            }
        }
        .onChange(of: viewModel.errorMessage){ oldValue, newValue in
            if viewModel.errorMessage != nil{
                DispatchQueue.main.async {
                    showingAlert = true
                }
            }
        }
        .onTapGesture {
            self.hideKeyboard()
        }
        var isDisable: Bool{
            return viewModel.isLoading || !viewModel.isValidEmail ||  !viewModel.isValidPassword
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(LanguageManager.shared)
}
struct LoadingView: View{
    @EnvironmentObject var languageManager: LanguageManager
    var doing: String?
    var title: String?
    @Binding var whileLoading: Bool
    var body: some View{
        HStack {
            if whileLoading {
                ProgressView()
                    .scaleEffect(0.8)
            }
            Text(whileLoading ? languageManager.localizedString(forKey: "loading...") : languageManager.localizedString(forKey: "login"))
        }
    }
}

