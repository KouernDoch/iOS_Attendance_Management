import SwiftUI
import Foundation

struct PINCodeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    @ObservedObject var pinCodeViewModel: PinCodeViewModel
    
    @Binding var showPin: Bool
    
    var body: some View {
        ZStack {
            VStack(spacing: 30) {
                PINCodeHeader()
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
            FallBackPINView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
                .environmentObject(languageManager)
        }
        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    await pinCodeViewModel.createPIN()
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
