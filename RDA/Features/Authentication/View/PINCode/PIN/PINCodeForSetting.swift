import SwiftUI
import Foundation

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

#Preview {
    PINCodeForSetting()
    .environmentObject(LanguageManager.shared)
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
                    
                    Text(languageManager.localizedString(forKey: "please_set_up_a_pin_to_proceed"))
                }
                
//                PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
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
        .onChange(of: pinCodeViewModel.oldPinCode) { _, newValue in
            if newValue.count >= 6 {
                isUpdate = true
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
