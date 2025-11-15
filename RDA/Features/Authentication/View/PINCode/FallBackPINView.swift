import SwiftUI
import Foundation

struct FallBackPINView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    @StateObject private var authViewModel = AuthViewModel()
    
    @StateObject var alertManager = NativeAlertManager.shared
    
    var role: UserRoles {
        authViewModel.getUserRole()
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                VStack(spacing: 30) {
                    Spacer()
                    Image(systemName: "lock.circle.dotted")
                        .padding(19)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                        .foregroundColor(.yellow)
                        .overlay {
                            Circle()
                                .stroke(Color.gra.opacity(0.2), lineWidth: 1)
                        }
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.prime.opacity(0.5), .prime.opacity(0.2),.whi]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(34)
                    
                    Text("enter_your_pin_to_swipe")
                    
                    
                    PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
                        .padding(.top)
                    
                    
                    if let errorMessage = pinCodeViewModel.errorMessage {
                        Text(languageManager.localizedString(forKey: errorMessage))
                            .foregroundColor(.red)
                            .font(.footnote)
                    }
                    
                    NumberPaid(pinCodeViewModel: pinCodeViewModel)
                }
            }
            .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
                if newValue.count == 6 {
                    let saved = pinCodeViewModel.getPinCode() ?? ""
                    //                    if !saved.isEmpty{
                    Task{
                        await pinCodeViewModel.verifyPIN()
                    }
                    //                        pinCodeViewModel.isMatchPin = true
                    //                        pinCodeViewModel.isUnlocked = true
                    //                        dismiss()
                    //                    } else {
                    
                    //                        pinCodeViewModel.isMatchPin = false
                    //                        pinCodeViewModel.errorMessage = "pin_not_match"
                    //                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    //                            withAnimation(.easeInOut) {
                    //                                pinCodeViewModel.pinCode = ""
                    //                                pinCodeViewModel.fallbackpin = ""
                    //                            }
                    //                        }
                }
            }
        }
        .nativeAlert(alert: $alertManager.alert)
    }
}

#Preview {
    FallBackPINView()
        .environmentObject(LanguageManager.shared)
}
