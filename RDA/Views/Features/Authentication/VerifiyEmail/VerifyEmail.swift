import SwiftUI

struct VerifyEmail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var otp: String = ""
    @FocusState private var focusedIndex: Int?
    @State private var otpDigits: [String] = Array(repeating: "", count: 6)
    @State var isResetPassword: Bool = false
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
                    HStack(spacing: 10){
                        ForEach(0..<6, id: \.self) { index in
                            TextField("", text: Binding(
                                get: { otpDigits[index] },
                                set: { newValue in
                                    if newValue.count <= 1 {
                                        otpDigits[index] = newValue
                                        
                                        // move to next index
                                        if !newValue.isEmpty && index < 5 {
                                            focusedIndex = index + 1
                                        }
                                    }
                                }
                            ))
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .background(colorScheme == .dark ? Color.gra.opacity(0.5) : Color.background)
                            .cornerRadius(12)
                            .cornerRadius(8)
                            .focused($focusedIndex, equals: index)
                            .font(.title2.bold())
                            .font(.custom(languageManager.getFont(), size: UIFont.labelFontSize))
                        }
                        
                    }
                }
            }
            PrimaryButton(title: "reset_password", action: {
                isResetPassword = true
            })
            .disabled(!isOTPFilled)
            .opacity(!isOTPFilled ? 0.5 : 1)
            HStack{
                Text(languageManager.localizedString(forKey:  "Haven’t got the email yet?"))       .font(.custom(languageManager.getFont(),
                                                                                                                 size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .opacity(0.4)
                LinkButton(title: "Resend OTP"){
                    
                }
            }
            Spacer()
        }
        .navigationDestination(isPresented: $isResetPassword) {
            ResetPassword()
        }
        .padding(.horizontal)
        .onAppear {
            focusedIndex = 0
        }
    }
        private var isOTPFilled: Bool {
            otpDigits.allSatisfy { !$0.isEmpty }
        }
        // Combine digits into one string
        private var otpCode: String {
            otpDigits.joined()
        }
    
        private func verifyOTP() {
            print("OTP entered: \(otpCode)")
        }
        
        private func resendOTP() {
            
        }
}

#Preview{
    VerifyEmail()
        .environmentObject(LanguageManager())
}
