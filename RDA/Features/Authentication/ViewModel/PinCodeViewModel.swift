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
    @Published var fallbackpin: String = ""
    @Published var isFaceId: Bool = false
    @Published var isMatchPin : Bool = false
    @Published var isSetPinCode : Bool = false
    @Published var isUnlocked: Bool = false
    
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
    
    func verifyPIN() async {
        isLoading = true
        do {
            let response = try await UserService.shared.createPIN()
            if response.status == "OK"{
                isVerified = true
                savePinCode()
                isSetPinCode = true
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't create or reset PIN.", message: error.localizedDescription)
            isVerified = false
        }
        isLoading = false
        
//        if pinCode.count == 6 {
//            isVerified = true
//            savePinCode()
//            isSetPinCode = true
//        } else {
//            isVerified = false
//        }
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
        UserDefaults.standard.removeObject(forKey: "pinCode")
    }
    
    func savePinCode() {
        UserDefaults.standard.set(pinCode, forKey: "pinCode")
    }
    
    func getPinCode() -> String? {
        return UserDefaults.standard.string(forKey: "pinCode")
    }
}
