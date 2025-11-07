//
//  FallBackPINView.swift
//  RDA
//
//  Created by sovanara  on 1/11/25.
//

import SwiftUI
import Foundation

struct FallBackPINView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    @StateObject private var authViewModel = AuthViewModel()
    @State private var isUnlocked: Bool = false
    @State private var showHome: Bool = false
    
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
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.footnote)
                    }
                    
                    NumberPaid(pinCodeViewModel: pinCodeViewModel)
                }
            }
            .onChange(of: pinCodeViewModel.pinCode) { _, newValue in
                if newValue.count == 6 {
                    let saved = pinCodeViewModel.getPinCode() ?? ""
                    if newValue == saved {
                        pinCodeViewModel.isMatchPin = true
                        isUnlocked = true
                        showHome = true
                    } else {
                        pinCodeViewModel.isMatchPin = false
                        pinCodeViewModel.errorMessage = "pin_not_match"
                        pinCodeViewModel.reset()
                    }
                }
            }
            .navigationDestination(isPresented: $showHome) {
                ContentView()
                    .environmentObject(languageManager)
                    .navigationBarBackButtonHidden(true)
            }
        }
    }
}

#Preview {
    FallBackPINView()
        .environmentObject(LanguageManager.shared)
}
