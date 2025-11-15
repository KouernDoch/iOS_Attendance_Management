import SwiftUI
import Foundation

struct PINCodeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    @ObservedObject private var pinCodeViewModel = PinCodeViewModel()
    
    var body: some View {
        ZStack {
            VStack(spacing: 30) {
                Image("KeyPinCodeYellow")
                    .resizable()
                    .frame(width: 70, height: 70)
                
                VStack(spacing: 10) {
                    Text("set_pin")
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.prime)
                    
                    Text(languageManager.localizedString(forKey: "please_set_up_a_pin_to_proceed"))
                }
                
                PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
                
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
                
                NumberPaid(pinCodeViewModel: pinCodeViewModel)
            }
            .padding()
        }
        .navigationDestination(isPresented: $pinCodeViewModel.isSetPinCode) {
            FallBackPINView()
                .environmentObject(languageManager)
        }
        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    await pinCodeViewModel.verifyPIN()
                }
            }
        }
        .onChange(of: pinCodeViewModel.isUnlocked) { oldValue, newValue in
            if newValue {
                dismiss()
            }
        }
    }
}

#Preview {
    PINCodeView()
    .environmentObject(LanguageManager.shared)
}
