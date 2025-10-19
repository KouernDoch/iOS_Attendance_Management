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
                        HStack{
                            ZStack(alignment: .trailing){
                                if isHide{
                                    TextFieldSecure(value: $viewModel.password)
                                }else{
                                    TextFieldBase(value: $viewModel.password, label: "Password")
                                }
                                Button(action: {
                                    isHide.toggle()
                                }, label: {
                                    Image(systemName: isHide ? "eye" : "eye.slash")
                                        .padding(.trailing, 12)
                                })
                                .buttonStyle(CustomButtonStyle())
                            }
                        }
                    }
                    HStack{
                        Spacer()
                        NavigationLink(destination: {
                            ForgotPassword()
                        }, label: {
                            Text("Fogot password!")
                        })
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
                    .background(viewModel.isFormValid ? Color.prime : Color.gray)
                    .foregroundStyle(Color.white)
                    .cornerRadius(12)
                    .disabled(viewModel.isLoading || !viewModel.isFormValid)
                    
                    // Show error message if login fails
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
