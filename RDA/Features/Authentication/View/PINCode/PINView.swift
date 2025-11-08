//
//  PINView.swift
//  RDA
//
//  Created by sovanara  on 7/11/25.
//


import SwiftUI
import Foundation

struct PinView: View {
    
    @StateObject var pinCodeViewModel = PinCodeViewModel()
    @EnvironmentObject var languageManager: LanguageManager
    
    var body: some View {
        let saved = pinCodeViewModel.getPinCode() ?? ""
        if saved.isEmpty {
            PINCodeView()
        } else {
            FallBackPINView()
        }
    }
}
