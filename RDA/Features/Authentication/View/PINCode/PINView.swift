import SwiftUI

struct PinView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    
    @ObservedObject var pinCodeViewModel: PinCodeViewModel
    @Binding var showPin: Bool
    
    var body: some View {
        let saved = pinCodeViewModel.getPinCode() ?? ""
        if !saved.isEmpty {
            PINCodeView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
        } else {
            FallBackPINView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
        }
    }
}
