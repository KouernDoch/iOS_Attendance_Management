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
                        VStack(alignment: .leading, spacing: 4) {
                            TextFieldEmail(value: $viewModel.email)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(
                                            viewModel.emailValidation.isValid ? Color.clear : Color.red,
                                            lineWidth: 1
                                        )
                                )
                            
                            if !viewModel.emailValidation.isValid {
                                HStack {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.caption)
                                    Text(viewModel.emailValidation.errorMessage ?? "")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                    Spacer()
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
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
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(
                                        viewModel.passwordValidation.isValid ? Color.clear : Color.red,
                                        lineWidth: 1
                                    )
                            )
                            
                            if !viewModel.passwordValidation.isValid {
                                HStack {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.caption)
                                    Text(viewModel.emailValidation.errorMessage ?? "")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                    Spacer()
                                }
                                .padding(.horizontal, 4)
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
                    
                    //                if let error = viewModel.errorMessage {
                    //                    HStack {
                    //                        Image(systemName: "exclamationmark.triangle.fill")
                    //                            .foregroundColor(.red)
                    //                        Text(error)
                    //                            .foregroundColor(.red)
                    //                            .multilineTextAlignment(.center)
                    //                    }
                    //                    .padding(.horizontal)
                    //                    .padding(.vertical, 8)
                    //                    .background(Color.red.opacity(0.1))
                    //                    .cornerRadius(8)
                    //                }
                    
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
            .navigationBarBackButtonHidden(true)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(LanguageManager.shared)
}
