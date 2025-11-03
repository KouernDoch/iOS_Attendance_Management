import SwiftUI
import Foundation

struct PINCodeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    
    var body: some View {
        ZStack {
            VStack(spacing: 30) {
                Image("KeyPinCode")
                    .resizable()
                    .frame(width: 70, height: 70)
                
                VStack(spacing: 10) {
                    Text("set_pin")
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.prime)
                    
                    Text("please_set_up_a_pin_to_proceed")
                }
                
                PINIndecatorView()
                
                if let errorMessage = pinCodeViewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.footnote)
                }
                
                if pinCodeViewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .tint(.blue)
                }

                Spacer()
                
                Button {
                    withAnimation(.smooth) {
                        pinCodeViewModel.isSixDigits.toggle()
                        pinCodeViewModel.pinCode = ""
                    }
                } label: {
                    Text(pinCodeViewModel.isSixDigits ? "switch_to_4_digits" : "switch_to_6_digits")
                }
                
                NumberPaid(
                    colorScheme: _colorScheme
                )
            }
            .padding()
            
        }
        .onChange(of: pinCodeViewModel.pinCode) { newValue,_ in
            let requiredLength = pinCodeViewModel.isSixDigits ? 6 : 4
            if newValue.count >= requiredLength {
                Task {
                    await pinCodeViewModel.verifyPIN()
                }
            }
        }
    }
}

#Preview {
    PINCodeView()
    .environmentObject(LanguageManager.shared)
}
