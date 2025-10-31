import SwiftUI
struct PasswordHide: View {
    @Binding var isHide: Bool
    @Binding var password: String
    var color: Color = .background
    var label: String?
    
    var body: some View {
        HStack{
            ZStack(alignment: .trailing){
                if isHide{
                    TextFieldSecure(value: $password, label: label ?? "Password")
                }else{
                    TextFieldBase(value: $password, label: label ?? "Password")
                }
                Button(action: {
                    isHide.toggle()
                }) {
                    HStack {
                        Image(isHide ? "close_eye" : "eye")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 20)
                            .clipped()
                    }
                }
                .buttonStyle(CustomButtonStyle())
                .frame(width: 30, height: 49)
                .padding(.trailing, 12)
                .background(Color.background)
                .cornerRadius(12)
            }
        }
    }
}
struct PasswordHideWhiteBackground: View {
    @Binding var isHide: Bool
    @Binding var password: String
    var color: Color = .whi
    var label: String?
    
    var body: some View {
        HStack{
            ZStack(alignment: .trailing){
                if isHide{
                    TextFieldSecureWhiteBackground(color: color, value: $password, label: label ?? "Password")
                }else{
                    TextFieldBackground(color: color, value: $password, label: label ?? "Password")
                }
                Button(action: {
                    isHide.toggle()
                }, label: {
                    Image(isHide ? "close_eye" : "eye")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 20)
                        .clipped()
                })
                .buttonStyle(CustomButtonStyle())
                .frame(width: 30, height: 49)
                .padding(.trailing, 12)
                .background(Color.background)
                .cornerRadius(12)
            }
        }
    }
}
#Preview{
    LoginView()
        .environmentObject(LanguageManager.shared)
}
