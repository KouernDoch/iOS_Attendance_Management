import SwiftUI

//struct PinView: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @ObservedObject var pinCodeViewModel: PinCodeViewModel
//    @Binding var showPin: Bool
//    
//    var body: some View {
//        VStack{
//            let saved = pinCodeViewModel.hasPIN
//            if !saved{
//                PINCodeView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
//            } else {
//                FallBackPINView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
//            }
//        }
//    }
//}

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
            // Set mode and clear pins when view appears
//            pinCodeViewModel.currentMode = saved ? .newPin : .newPin
            pinCodeViewModel.clearPins()
        }
    }
}
