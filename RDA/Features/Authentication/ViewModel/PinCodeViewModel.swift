//
//  PinCodeViewModel.swift
//  RDA
//
//  Created by sovanara  on 3/11/25.
//

import SwiftUI
import Foundation
import Combine

@MainActor
class PinCodeViewModel : ObservableObject {
    @Published var pinCode: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isVerified: Bool = false
    
    @Published var isSixDigits: Bool = false
    @Published var fallbackpin: String = ""
    @Published var isFaceId: Bool = false
    @Published var pincodeType: PincodeType = .sixDigit
    
    
    
    
    
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupValidation()
    }
    
    private func setupValidation() {
        $pinCode
            .dropFirst()
            .sink { [weak self] _ in
                self?.errorMessage = nil
                self?.isVerified = false
            }
            .store(in: &cancellables)
    }
    
//    func verifyPIN() async {
//        guard pinCode.count == 7 else {
//            errorMessage = "Please enter a 6-digit PIN."
//            return
//        }
//        
//        isLoading = true
//        errorMessage = nil
//        
//        try? await Task.sleep(nanoseconds: 1_000_000_000)
//        
//        if pinCode == "123456" {
//            isVerified = true
//        } else {
//            errorMessage = "Invalid OTP Code. Please try again."
//        }
//        
//        isLoading = false
//    }
    
    func verifyPIN() async {
        if pinCode.count == 6 {
            isVerified = true
        } else {
            isVerified = false
        }
    }
    
    func addValue(_value: Int) {
        let maxLength = 6
        
        if pinCode.count < maxLength {
            pinCode += "\(_value)"
        }
        if fallbackpin.count < maxLength {
            fallbackpin += "\(_value)"
        }
    }
    
    func removeValue() {
        if !pinCode.isEmpty {
            pinCode.removeLast()
        }
        if !fallbackpin.isEmpty {
            fallbackpin.removeLast()
        }
    }
    
    func reset() {
        pinCode = ""
        fallbackpin = ""
    }
}

