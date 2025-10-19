import SwiftUI

struct VerifyEmail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var otp: String = ""
    @FocusState private var focusedIndex: Int?
    @State private var otpDigits: [String] = Array(repeating: "", count: 6)
    var body: some View {
        VStack(alignment: .leading, spacing: 16){
            VStack(alignment: .leading, spacing: 12){
                Group{
                    Text(languageManager.localizedString(forKey:  "check your_email"))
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
                
            })
            .disabled(otp.isEmpty)
            .opacity(otp.isEmpty ? 0.5 : 1)
            HStack{
                Text(languageManager.localizedString(forKey:  "Haven’t got the email yet?"))       .font(.custom(languageManager.getFont(),
                                                                                                                 size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .opacity(0.4)
                LinkButton(title: "Resend OTP"){
                    
                }
            }
            Spacer()
        }
        .padding(.horizontal)
    }
}

#Preview{
    VerifyEmail()
        .environmentObject(LanguageManager())
}
