//
//  PINIndecatorView.swift
//  RDA
//
//  Created by sovanara  on 1/11/25.
//
import SwiftUI
import Foundation

struct PINIndecatorView : View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @ObservedObject var pinCodeViewModel: PinCodeViewModel
    
    var body: some View {
        HStack(spacing: 20){
            ForEach(0..<6){ index in
                Circle()
                    .fill(pinCodeViewModel.pinCode.count > index || pinCodeViewModel.fallbackpin.count > index ? Color.prime : Color.clear)
                    .frame(width: 20, height: 20)
                    .overlay {
                        Circle()
                            .stroke(colorScheme == .dark ? Color.white : Color.prime.opacity(0.5), lineWidth: 1)
                    }
            }
        }
    }
}

struct OldPINIndecatorView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @EnvironmentObject var pinCodeViewModel: PinCodeViewModel
    
    var body: some View {
        HStack(spacing: 20){
            ForEach(0..<6){ index in
                Circle()
                    .fill(pinCodeViewModel.oldPinCode.count > index || pinCodeViewModel.fallbackpin.count > index ? Color.prime : Color.clear)
                    .frame(width: 20, height: 20)
                    .overlay {
                        Circle()
                            .stroke(colorScheme == .dark ? Color.white : Color.prime.opacity(0.5), lineWidth: 1)
                    }
            }
        }
    }
}


#Preview {
    PINIndecatorView(pinCodeViewModel: PinCodeViewModel())
        .environmentObject(LanguageManager.shared)
}
