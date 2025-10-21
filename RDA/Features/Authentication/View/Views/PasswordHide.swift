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
                }, label: {
                    Image(systemName: isHide ? "eye" : "eye.slash")
                        .padding(.trailing, 12)
                })
                .buttonStyle(CustomButtonStyle())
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
                    Image(systemName: isHide ? "eye" : "eye.slash")
                        .padding(.trailing, 12)
                })
                .buttonStyle(CustomButtonStyle())
            }
        }
    }
}
