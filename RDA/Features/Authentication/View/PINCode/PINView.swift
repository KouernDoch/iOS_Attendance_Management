import SwiftUI

struct PinView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var pinCodeViewModel: PinCodeViewModel
    @Binding var showPin: Bool
    @State private var hasCheckedStatus = false
    
    var body: some View {
        VStack{
            if pinCodeViewModel.isLoading && !hasCheckedStatus {
                ProgressView()
            } else {
                let saved = pinCodeViewModel.hasPIN
                if !saved{
                    PINCodeView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
                } else {
                    FallBackPINView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
                }
            }
        }
        .task {
            // Check PIN status when view appears
            if !hasCheckedStatus {
                await pinCodeViewModel.checkStatus()
                hasCheckedStatus = true
            }
            pinCodeViewModel.clearPins()
            // Only reset unlock state if it was previously true to avoid unnecessary state changes
            if pinCodeViewModel.isUnlocked {
                pinCodeViewModel.isUnlocked = false
            }
            if pinCodeViewModel.isMatchPin {
                pinCodeViewModel.isMatchPin = false
            }
        }
    }
}
