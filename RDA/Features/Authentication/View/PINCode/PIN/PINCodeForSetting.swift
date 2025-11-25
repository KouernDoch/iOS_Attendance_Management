import SwiftUI
//struct CreatePINCode: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme
//    @Environment(\.dismiss) private var dismiss
//    
//    @EnvironmentObject private var pinCodeViewModel: PinCodeViewModel
//    
//    var body: some View {
//        ZStack {
//            VStack(spacing: 30) {
//                Image("KeyPinCodeYellow")
//                    .resizable()
//                    .frame(width: 70, height: 70)
//                
//                VStack(spacing: 10) {
//                    Text("set_pin")
//                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
//                        .fontWeight(.semibold)
//                        .foregroundColor(Color.prime)
//                    
//                    Text(languageManager.localizedString(forKey: "please_set_up_a_pin_to_proceed"))
//                }
//                
//                PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
//                
//                if let errorMessage = pinCodeViewModel.errorMessage {
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .font(.footnote)
//                }
//                
//                if pinCodeViewModel.isLoading {
//                    ProgressView()
//                        .progressViewStyle(CircularProgressViewStyle())
//                        .tint(.blue)
//                }
//
//                Spacer()
//                
//                NumberPaid(pinCodeViewModel: pinCodeViewModel)
//            }
//            .padding()
//        }
//        .onAppear {
//            pinCodeViewModel.currentMode = .newPin
//            pinCodeViewModel.clearPins()
//        }
//        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
//            if newValue.count >= 6 {
//                Task {
//                    await pinCodeViewModel.createPIN()
//                }
//            }
//        }
//        .onChange(of: pinCodeViewModel.isSetPinCode) { _, newValue in
//            if newValue {
//                dismiss()
//            }
//        }
//    }
//}
//
//struct PINCodeForSetting: View {
//    @StateObject var pinCodeViewModel = PinCodeViewModel()
//    @State var isUpdate: Bool = false
//    
//    var body: some View {
//        Group{
//            let saved = pinCodeViewModel.hasPIN
//            if !saved{
//                CreatePINCode()
//                    .environmentObject(pinCodeViewModel)
//            }else{
//                if !isUpdate{
//                    oldPINCode(isUpdate: $isUpdate)
//                        .environmentObject(pinCodeViewModel)
//                }else{
//                    UpdatePINCode()
//                        .environmentObject(pinCodeViewModel)
//                }
//            }
//        }
//        .task {
//            await pinCodeViewModel.checkStatus()
//        }
//    }
//}
//
//struct oldPINCode: View {
//    @Binding var isUpdate: Bool
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme
//    @Environment(\.dismiss) private var dismiss
//    
//    @EnvironmentObject private var pinCodeViewModel: PinCodeViewModel
//    
//    var body: some View {
//        ZStack {
//            VStack(spacing: 30) {
//                Image("KeyPinCodeYellow")
//                    .resizable()
//                    .frame(width: 70, height: 70)
//                
//                VStack(spacing: 10) {
//                    Text(LanguageManager.shared.localizedString(forKey: "old_pin"))
//                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
//                        .fontWeight(.semibold)
//                        .foregroundColor(Color.prime)
//                    
//                    Text(languageManager.localizedString(forKey: "enter_your_current_pin"))
//                }
//                
//                OldPINIndecatorView()
//                    .environmentObject(pinCodeViewModel)
//                
//                if let errorMessage = pinCodeViewModel.errorMessage {
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .font(.footnote)
//                }
//                
//                if pinCodeViewModel.isLoading {
//                    ProgressView()
//                        .progressViewStyle(CircularProgressViewStyle())
//                        .tint(.blue)
//                }
//
//                Spacer()
//                
//                NumberPaid(pinCodeViewModel: pinCodeViewModel)
//            }
//            .padding()
//        }
//        .onAppear {
//            pinCodeViewModel.currentMode = .oldPin
//            pinCodeViewModel.clearPins()
//        }
//        .onChange(of: pinCodeViewModel.oldPinCode) { _, newValue in
//            if newValue.count >= 6 {
//                Task {
//                    await pinCodeViewModel.verifyOldPIN()
//                    
//                    if pinCodeViewModel.isOldPinVerified {
//                        isUpdate = true
//                    }
//                }
//            }
//        }
//        .onChange(of: pinCodeViewModel.isSetPinCode) { _, newValue in
//            if newValue {
//                dismiss()
//            }
//        }
//    }
//}
//
//struct UpdatePINCode: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme
//    @Environment(\.dismiss) private var dismiss
//    
//    @EnvironmentObject private var pinCodeViewModel: PinCodeViewModel
//    
//    var body: some View {
//        ZStack {
//            VStack(spacing: 30) {
//                Image("KeyPinCodeYellow")
//                    .resizable()
//                    .frame(width: 70, height: 70)
//                
//                VStack(spacing: 10) {
//                    Text("update_pin")
//                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
//                        .fontWeight(.semibold)
//                        .foregroundColor(Color.prime)
//                    
//                    Text(languageManager.localizedString(forKey: "enter_your_new_pin"))
//                }
//                
//                PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
//                
//                if let errorMessage = pinCodeViewModel.errorMessage {
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .font(.footnote)
//                }
//                
//                if pinCodeViewModel.isLoading {
//                    ProgressView()
//                        .progressViewStyle(CircularProgressViewStyle())
//                        .tint(.blue)
//                }
//
//                Spacer()
//                
//                NumberPaid(pinCodeViewModel: pinCodeViewModel)
//            }
//            .padding()
//        }
//        .onAppear {
//            pinCodeViewModel.currentMode = .newPin
//            pinCodeViewModel.pinCode = ""
//            pinCodeViewModel.errorMessage = nil
//        }
//        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
//            if newValue.count >= 6 {
//                Task {
//                    await pinCodeViewModel.updatePIN()
//                }
//            }
//        }
//        .onChange(of: pinCodeViewModel.isSetPinCode) { _, newValue in
//            if newValue {
//                dismiss()
//            }
//        }
//    }
//}

// MARK: - Views (CreatePINCode.swift)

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
                    Text(LanguageManager.shared.localizedString(forKey: "old_pin"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.prime)
                    
                    Text(languageManager.localizedString(forKey: "enter_your_current_pin"))
                }
                
                OldPINIndecatorView()
                    .environmentObject(pinCodeViewModel)
                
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
        .onAppear {
            pinCodeViewModel.currentMode = .oldPin
            pinCodeViewModel.clearPins()
        }
        .onChange(of: pinCodeViewModel.oldPinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    // Verify old PIN first
                    await pinCodeViewModel.verifyOldPIN()
                    
                    // Only proceed if verification successful
                    if pinCodeViewModel.isOldPinVerified {
                        isUpdate = true
                    }
                    // If verification failed, oldPinCode is already cleared in verifyOldPIN()
                    // The UI will automatically update to show empty circles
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
        .onAppear {
            pinCodeViewModel.currentMode = .newPin
            pinCodeViewModel.pinCode = "" // Clear only new PIN, keep old PIN
            pinCodeViewModel.errorMessage = nil
        }
        .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
            if newValue.count >= 6 {
                Task {
                    await pinCodeViewModel.updatePIN()
                    // After updatePIN(), both pins are cleared
                    // The UI will automatically update to show empty circles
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
