import SwiftUI
struct PasswordHide: View {
    @Environment(\.colorScheme) var colorScheme
    @Binding var isHide: Bool
    @Binding var password: String
    var color: Color = .background
    var label: String?
    
    var body: some View {
        HStack{
            ZStack(alignment: .trailing){
                if isHide{
                    TextFieldSecure(value: $password, trailingPadding: 38, label: label ?? "password")
                }else{
                    TextFieldBase(value: $password, trailingPadding: 38, label: label ?? "Password")
                        .textContentType(.password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                Button(action: {
                    isHide.toggle()
                }) {
                    HStack {
                        Image(isHide ? (colorScheme == .dark ? "close_eye_light" : "close_eye") : (colorScheme == .dark ? "eye_light" : "eye"))
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 20)
                            .clipped()
                    }
                }
                .buttonStyle(CustomButtonStyle())
                .frame(width: 30, height: 49)
                .padding(.trailing, 12)
                .cornerRadius(12)
            }
        }
    }
}
struct PasswordHideWhiteBackground: View {
    @Environment(\.colorScheme) var colorScheme
    @Binding var isHide: Bool
    @Binding var password: String
    var color: Color = .whi
    var label: String?
    
    var body: some View {
        HStack{
            ZStack(alignment: .trailing){
                if isHide{
                    TextFieldSecureWhiteBackground(color: color, value: $password, trailingPadding: 38, label: label ?? "Password")
                }else{
                    TextFieldBackground(color: color, value: $password, trailingPadding: 38, label: label ?? "Password")
                        .textContentType(.password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                Button(action: {
                    isHide.toggle()
                }, label: {
                    Image(isHide ? (colorScheme == .dark ? "close_eye_light" : "close_eye") : (colorScheme == .dark ? "eye_light" : "eye"))
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 20)
                        .clipped()
                })
                .buttonStyle(CustomButtonStyle())
                .frame(width: 30, height: 49)
                .padding(.trailing, 12)
                .cornerRadius(12)
            }
        }
    }
}
#Preview{
    LoginView()
        .environmentObject(LanguageManager.shared)
}
