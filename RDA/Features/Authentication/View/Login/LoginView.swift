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
                    VStack(spacing: 12){
                        // Email field
                        TextFieldEmail(value: $viewModel.email)
                        
                        // Password field
                        PasswordHide(isHide: $isHide, password: $viewModel.password)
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
                    PrimaryButton(title: viewModel.isLoading ? "logining..." : "login", backgroundColor: viewModel.isFormValid && !viewModel.isLoading ? Color.prime : Color.gray, action: {
                        Task {
                            await viewModel.login()
                        }
                    })
                    .foregroundStyle(Color.white)
                    .cornerRadius(12)
                    .disabled(viewModel.isLoading || !viewModel.isFormValid)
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
            Text(whileLoading ? languageManager.localizedString(forKey: "logging_in...") : languageManager.localizedString(forKey: "login"))
        }
    }
}

