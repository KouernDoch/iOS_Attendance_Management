import SwiftUI
struct CreatePINCode: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var pinCodeViewModel: PinCodeViewModel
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
                Spacer()
                NumberPaid(pinCodeViewModel: pinCodeViewModel)
            }
            .padding()
        }
        .onAppear {
            pinCodeViewModel.currentMode = .newPin
            pinCodeViewModel.clearPins()
        }
        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    await pinCodeViewModel.createPIN()
                }
            }
        }
        .onChange(of: pinCodeViewModel.isSetPinCode) { _, newValue in
            if newValue {
                dismiss()
            }
        }
    }
}

struct PINCodeForSetting: View {
    @StateObject var pinCodeViewModel = PinCodeViewModel()
    @State var isUpdate: Bool = false
    
    var body: some View {
        Group{
            let saved = pinCodeViewModel.hasPIN
            if !saved{
                CreatePINCode()
                    .environmentObject(pinCodeViewModel)
            }else{
                if !isUpdate{
                    oldPINCode(isUpdate: $isUpdate)
                        .environmentObject(pinCodeViewModel)
                }else{
                    UpdatePINCode()
                        .environmentObject(pinCodeViewModel)
                }
            }
        }
        .task {
            await pinCodeViewModel.checkStatus()
        }
    }
}

struct oldPINCode: View {
    @Binding var isUpdate: Bool
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject private var pinCodeViewModel: PinCodeViewModel
    var body: some View {
        ZStack {
            VStack(spacing: 30) {
                Image("KeyPinCodeYellow")
                    .resizable()
                    .frame(width: 70, height: 70)
                VStack(spacing: 10) {
                    Text(LanguageManager.shared.localizedString(forKey: "set_pin"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.prime)
                    Text(languageManager.localizedString(forKey: "please_set_up_a_pin_to_proceed"))
                }
                OldPINIndecatorView()
                    .environmentObject(pinCodeViewModel)
                Spacer()
                NumberPaid(pinCodeViewModel: pinCodeViewModel)
            }
            .padding()
        }
        .overlay{
            if pinCodeViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            }
        }
        .onAppear {
            pinCodeViewModel.currentMode = .oldPin
            pinCodeViewModel.clearPins()
        }
        .onChange(of: pinCodeViewModel.oldPinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    await pinCodeViewModel.verifyOldPIN()
                    if pinCodeViewModel.isOldPinVerified {
                        isUpdate = true
                    }
                }
            }
        }
        .onChange(of: pinCodeViewModel.isSetPinCode) { _, newValue in
            if newValue {
                dismiss()
            }
        }
    }
}

struct UpdatePINCode: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject private var pinCodeViewModel: PinCodeViewModel
    
    var body: some View {
        ZStack {
            VStack(spacing: 30) {
                Image("KeyPinCodeYellow")
                    .resizable()
                    .frame(width: 70, height: 70)
                VStack(spacing: 10) {
                    Text("update_pin")
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.prime)
                    
                    Text(languageManager.localizedString(forKey: "enter_your_new_pin"))
                }
                PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
                Spacer()
                NumberPaid(pinCodeViewModel: pinCodeViewModel)
            }
            .padding()
        }
        .overlay{
            if pinCodeViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            }
        }
        .onAppear {
            pinCodeViewModel.currentMode = .newPin
            pinCodeViewModel.pinCode = ""
            pinCodeViewModel.errorMessage = nil
        }
        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    await pinCodeViewModel.updatePIN()
                }
            }
        }
        .onChange(of: pinCodeViewModel.isSetPinCode) { _, newValue in
            if newValue {
                dismiss()
            }
        }
    }
}

#Preview {
    PINCodeForSetting()
        .environmentObject(LanguageManager.shared)
}
