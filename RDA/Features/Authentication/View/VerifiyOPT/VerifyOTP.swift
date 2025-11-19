import SwiftUI

struct VerifyOTP: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject private var otpViewModel = VerifyOTPViewModel()
    
    @ObservedObject var forgotPasswordViewModel: ForgotPasswordViewModel
    
    @FocusState var isKeyboardShowing: Bool
    
    @State var isResetPassword: Bool = false
    @State var remainTime: Int = 180
    @State var timerActive: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16){
            VStack(alignment: .leading, spacing: 12){
                Group{
                    Text(languageManager.localizedString(forKey:  "check_your_email"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle:
                                            .title2).pointSize))
                    Text(languageManager.localizedString(forKey:  "reset_link_message"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    
                    HStack(spacing: 0){
                        ForEach(0..<6, id: \.self){ index in
                            OTPBox(index)
                        }
                    }
                    .background(content: {
                        TextField("", text: $otpViewModel.otp.limit(6))
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .frame(width: 1, height: 1)
                            .opacity(0.001)
                            .blendMode(.screen)
                            .background(colorScheme == .dark ? Color.gra.opacity(0.5) : Color.background)
                            .focused($isKeyboardShowing)
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.labelFontSize))
                    })
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isKeyboardShowing = true
                    }
                    if let error = otpViewModel.errorMessage{
                        Text("\(error)")
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .foregroundStyle(Color.error)
                    }
                }
            }
            PrimaryButton(title: otpViewModel.isLoading ? "loading..." : "reset_password", action: {
                Task{
                 await otpViewModel.verifyOTP()
                    if otpViewModel.isVerified == true{
                        isResetPassword = true
                    }
                }
            })
            .disableWithOpacity(otpViewModel.otp.count < 6)
            HStack{
                Text(languageManager.localizedString(forKey:  "Haven’t got the email yet?"))       .font(.custom(languageManager.getFont(),
                                                                                                                 size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .opacity(0.4)
                Text("\(formatTime(remainTime))")
                    .foregroundColor(remainTime > 0 ? .blue : .red)
                    .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                Spacer()
                LinkButton(title: "Resend OTP"){
                    Task{
                        remainTime = 180
                        timerActive = true
                        await forgotPasswordViewModel.forgotPassword()
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                .opacity(remainTime > 0 ? 0.3 : 1)
                .disabled(remainTime > 0)
            }
            Spacer()
        }
        .navigationDestination(isPresented: $isResetPassword) {
            ResetPassword()
        }
        .padding(.horizontal)
        .toolbar{
            ToolbarItem(placement: .keyboard){
                Button(action: {
                    isKeyboardShowing.toggle()
                }, label: {
                    Text(languageManager.localizedString(forKey: "done"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                })
                .buttonStyle(CustomButtonStyle())
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .onAppear {
            timerActive = true
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            if timerActive && remainTime > 0 {
                remainTime -= 1
            } else if remainTime == 0 {
                timerActive = false
            }
        }
    }
    
    
    func formatTime(_ seconds: Int) -> String{
        let mininutes = seconds / 60
        let second = seconds % 60
        return String(format: "%02d:%02d", mininutes, second)
        
    }
    
    
    @ViewBuilder
    func OTPBox(_ index: Int)-> some View{
        ZStack{
            if otpViewModel.otp.count > index {
                let startIndex = otpViewModel.otp.startIndex
                let charIndex = otpViewModel.otp.index(startIndex, offsetBy: index)
                let charToString = String(otpViewModel.otp[charIndex])
                Text(charToString)
                    .bold()
            } else {
                Text("")
            }
        }
        .frame(width: 45, height: 45)
        .background{
            let status = (isKeyboardShowing && otpViewModel.otp.count == index)
            
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(status ? .prime : .gra, lineWidth: status ? 1 : 0.5)
                .animation(.easeInOut(duration: 0.2), value: status)
        }
        .frame(maxWidth: .infinity)
        .onTapGesture {
            self.hideKeyboard()
        }
    }
}

extension String {
    mutating func limit(_ length: Int) {
        if count > length {
            self = String(prefix(length))
        }
    }
}

#Preview{
    VerifyOTP(forgotPasswordViewModel: ForgotPasswordViewModel())
        .environmentObject(LanguageManager.shared)
}
