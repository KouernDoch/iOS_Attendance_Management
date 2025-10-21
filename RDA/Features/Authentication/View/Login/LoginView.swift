import SwiftUI
struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @StateObject var languageManager = LanguageManager()
    @Environment(\.colorScheme) var  colorScheme: ColorScheme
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
                            Text(languageManager.localizedString(forKey:  "forgot_password") + " ?")
                        })
                        .buttonStyle(CustomButtonStyle())
                    }
                    Button(action: {
                        Task {
                            await viewModel.login()
                        }
                    }) {
                        LoadingView(whileLoading: $viewModel.isLoading)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(viewModel.isFormValid ? Color.prime : Color.gray)
                    .foregroundStyle(Color.white)
                    .cornerRadius(12)
                    .disabled(viewModel.isLoading || !viewModel.isFormValid)
                    
                    if let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(error)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    // Show login instructions
                    VStack(spacing: 4) {
                        Text("Test Login Credentials:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("admin@gmail.com / admin123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("student@gmail.com / student123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("staff@gmail.com / staff123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal)
            }
            .navigationBarBackButtonHidden(true)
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
