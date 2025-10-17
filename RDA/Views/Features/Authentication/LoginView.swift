import SwiftUI
struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @StateObject var languageManager = LanguageManager()
    var body: some View {
        ZStack{
            Color(UIColor.systemBackground).ignoresSafeArea(.all)
            VStack(spacing: 16) {
                Text(languageManager.localizedString(forKey: "login_here"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                    .foregroundStyle(Color.prime)
                    .bold()
                
                HStack{
                    Text(languageManager.localizedString(forKey: "Welcome_back_you’ve_been_missed!"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)

                
                VStack{
                    TextField("Email", text: $viewModel.email)
                        .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
                        .padding()
                        .background(Color.background)
                        .cornerRadius(10)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    SecureField("Password", text: $viewModel.password)
                        .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
                        .padding()
                        .background(Color.background)
                        .cornerRadius(10)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    
                }
                Button(action: {
                    Task {
                        await viewModel.login()
                    }
                }) {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                        Text(viewModel.isLoading ? languageManager.localizedString(forKey: "logging_in...") : languageManager.localizedString(forKey: "login"))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.prime)
                .foregroundStyle(Color.white)
                .cornerRadius(12)
                .disabled(viewModel.isLoading)
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
                
                // Show mock data indicator
                if viewModel.isUsingMockData {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("Using Mock Data - API Unavailable")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                }
                
                // Mock data button for testing
                Button("Login with Mock Data") {
                    viewModel.loginWithMockData()
                }
                .buttonStyle(.bordered)
                .foregroundColor(.blue)
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(LanguageManager.shared)
}
