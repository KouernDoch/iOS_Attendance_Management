import SwiftUI
import Foundation

struct CreatePINCode: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    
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
    var body: some View {
        let saved = pinCodeViewModel.hasPIN
        if !saved{
            CreatePINCode()
                .environmentObject(pinCodeViewModel)
        }else{
            UpdatePINCode()
                .environmentObject(pinCodeViewModel)
        }
    }
}



struct UpdatePINCode: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    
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
