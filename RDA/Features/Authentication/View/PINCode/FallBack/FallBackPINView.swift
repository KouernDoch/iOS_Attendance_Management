import SwiftUI
import Foundation

struct FallBackPINView: View {

    @EnvironmentObject var languageManager: LanguageManager
    
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject var alertManager = NativeAlertManager.shared
    
    @ObservedObject var pinCodeViewModel: PinCodeViewModel
    @Binding var showPin: Bool
    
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
                        .font(.custom(languageManager.getFont(),
                            size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                        .foregroundColor(.yellow)
                        .overlay {
                            Circle()
                                .stroke(Color.gra.opacity(0.2), lineWidth: 1)
                        }
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.prime.opacity(0.5),
                                          .prime.opacity(0.2),.whi]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(34)
                    Text(LanguageManager.shared.localizedString(forKey: "enter_your_pin_to_swipe"))
                        .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    PINIndecatorView(pinCodeViewModel: pinCodeViewModel)
                        .padding(.top)
                    if let errorMessage = pinCodeViewModel.errorMessage {
                        ErrorMessage(message: errorMessage)
                    }
                    NumberPaid(pinCodeViewModel: pinCodeViewModel)
                }
            }
            .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
                if newValue.count == 6 {
                    Task{
                        await pinCodeViewModel.verifyPIN()
                    }
                }
            }
            .onChange(of: pinCodeViewModel.isUnlocked){
                showPin = false
            }
        }
        .nativeAlert(alert: $alertManager.alert)
    }
}
