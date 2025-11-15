//
//  PINView.swift
//  RDA
//
//  Created by sovanara  on 7/11/25.
//


import SwiftUI
import Foundation

struct PinView: View {
    
    @ObservedObject var pinCodeViewModel: PinCodeViewModel
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var showPin: Bool
    
    var body: some View {
        let saved = pinCodeViewModel.getPinCode() ?? ""
        if !saved.isEmpty {
            PINCodeView(showPin: $showPin, pinCodeViewModel: pinCodeViewModel)
        } else {
            FallBackPINView(pinCodeViewModel: pinCodeViewModel, showPin: $showPin)
        }
//        VStack{
//            TextField("PINCode: ", text: $pinCodeViewModel.pinCode)
//            Button("Submit"){
//                Task{
//                    await pinCodeViewModel.verifyPIN()
//                }
//            }
//            if let error = pinCodeViewModel.errorMessage{
//                Text("Erorr: \(error)")
//            }
//        }
    }
}
