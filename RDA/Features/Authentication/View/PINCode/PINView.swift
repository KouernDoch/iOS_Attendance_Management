import SwiftUI
struct PinView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var pinCodeViewModel: PinCodeViewModel
    @Binding var showPin: Bool
    
    var body: some View {
        VStack{
            let saved = pinCodeViewModel.hasPIN
            if !saved{
                PINCodeView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
            } else {
                FallBackPINView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
            }
        }
        .onAppear {
            pinCodeViewModel.resetPinState()
            Task{
                await pinCodeViewModel.checkStatus()
            }
        }
    }
}
