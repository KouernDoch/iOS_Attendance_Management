//import SwiftUI
//import Foundation
//import Combine
//
//@MainActor
//class PinCodeViewModel : ObservableObject {
//    @Published var pinCode: String = ""
//    @Published var oldPinCode: String = ""
//    
//    @Published var isLoading: Bool = false
//    @Published var errorMessage: String?
//    
//    @Published var isVerified: Bool = false
//    @Published var fallbackpin: String = ""
//    
//    @Published var isFaceId: Bool = false
//    @Published var isMatchPin : Bool = false
//    
//    @Published var isSetPinCode : Bool = false
//    @Published var isUnlocked: Bool = false
//    
//    @Published var hasPIN: Bool = false
//    @Published var isOldPinVerified: Bool = false
//    
//    private var cancellables = Set<AnyCancellable>()
//    
//    // Track which PIN we're currently entering
//    enum PinEntryMode {
//        case newPin
//        case oldPin
//    }
//    @Published var currentMode: PinEntryMode = .newPin
//    
//    init() {
//        setupValidation()
//    }
//    
//    private func setupValidation() {
//        $pinCode
//            .dropFirst()
//            .sink { [weak self] _ in
//                self?.errorMessage = nil
//                self?.isVerified = false
//            }
//            .store(in: &cancellables)
//        
//        $oldPinCode
//            .dropFirst()
//            .sink { [weak self] _ in
//                self?.errorMessage = nil
//                self?.isOldPinVerified = false
//            }
//            .store(in: &cancellables)
//    }
//    
//    func verifyPIN() async {
//        isLoading = true
//        errorMessage = nil
//        do {
//            let response = try await UserService.shared.varifyPIN(pin: pinCode)
//            if response.status == "OK"{
//                print("Your verify PIN success")
//                isMatchPin = true
//                isUnlocked = true
//                pinCode = ""
//                clearPins()
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            NativeAlertManager.shared.showError(title: "Can't verify PIN.", message: error.localizedDescription)
//            isMatchPin = false
//            isUnlocked = false
//            clearPins()
//        }
//        isLoading = false
//    }
//    
//    func verifyOldPIN() async {
//        isLoading = true
//        errorMessage = nil
//        do {
//            let response = try await UserService.shared.varifyPIN(pin: oldPinCode)
//            if response.status == "OK"{
//                print("Old PIN verified successfully")
//                isOldPinVerified = true
//            }
//        }catch{
//            errorMessage = "Incorrect old PIN"
//            NativeAlertManager.shared.showError(title: "Verification Failed", message: "The old PIN you entered is incorrect")
//            isOldPinVerified = false
//        }
//        isLoading = false
//    }
//    
//    func createPIN() async {
//        isLoading = true
//        errorMessage = nil
//        do {
//            let response = try await UserService.shared.createPIN(pin: pinCode, confirmPIN: pinCode)
//            print("Status code: \(response.status ?? "")")
//            if response.status == "OK"{
//                print("Your create or update PIN success")
//                isVerified = true
//                isSetPinCode = true
//                pinCode = "" // Clear on success
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            NativeAlertManager.shared.showError(title: "Can't create or reset PIN.", message: error.localizedDescription)
//            isVerified = false
//            isSetPinCode = false
//            pinCode = "" // Clear on error
//        }
//        isLoading = false
//    }
//    
//    func updatePIN() async {
//        isLoading = true
//        errorMessage = nil
//        do {
//            let response = try await UserService.shared.updatePIN(pin: oldPinCode, confirmPIN: pinCode)
//            print("Status code: \(response.status ?? "")")
//            if response.status == "OK"{
//                print("Update PIN success")
//                isVerified = true
//                isSetPinCode = true
//                pinCode = ""
//                oldPinCode = ""
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            NativeAlertManager.shared.showError(title: "Can't update PIN.", message: error.localizedDescription)
//            isVerified = false
//            isSetPinCode = false
//            pinCode = ""
//            oldPinCode = ""
//        }
//        isLoading = false
//    }
//    
//    func checkStatus() async{
//        isLoading = true
//        do{
//            let response = try await UserService.shared.checkStatus()
//            print("\(response.message ?? "")")
//            if response.status == "OK"{
//                hasPIN = true
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            print("error: \(error.localizedDescription)")
//            hasPIN = false
//        }
//        isLoading = false
//    }
//    
//    func addValue(_value: Int) {
//        let maxLength = 6
//        
//        if currentMode == .oldPin {
//            if oldPinCode.count < maxLength {
//                oldPinCode += "\(_value)"
//            }
//        } else {
//            if pinCode.count < maxLength {
//                pinCode += "\(_value)"
//            }
//        }
//        
//        if fallbackpin.count < maxLength {
//            fallbackpin += "\(_value)"
//        }
//    }
//    
//    func removeValue() {
//        if currentMode == .oldPin {
//            if !oldPinCode.isEmpty {
//                oldPinCode.removeLast()
//            }
//        } else {
//            if !pinCode.isEmpty {
//                pinCode.removeLast()
//            }
//        }
//        
//        if !fallbackpin.isEmpty {
//            fallbackpin.removeLast()
//        }
//    }
//    
//    func clearPins() {
//        pinCode = ""
//        oldPinCode = ""
//        errorMessage = nil
//        isOldPinVerified = false
//    }
//}

import SwiftUI
import Foundation
import Combine

@MainActor
class PinCodeViewModel : ObservableObject {
    @Published var pinCode: String = ""
    @Published var oldPinCode: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    @Published var isVerified: Bool = false
    @Published var fallbackpin: String = ""
    
    @Published var isFaceId: Bool = false
    @Published var isMatchPin : Bool = false
    
    @Published var isSetPinCode : Bool = false
    @Published var isUnlocked: Bool = false
    
    @Published var hasPIN: Bool = false
    @Published var isOldPinVerified: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    // Track which PIN we're currently entering
    enum PinEntryMode {
        case newPin
        case oldPin
    }
    @Published var currentMode: PinEntryMode = .newPin
    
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
        
        $oldPinCode
            .dropFirst()
            .sink { [weak self] _ in
                self?.errorMessage = nil
                self?.isOldPinVerified = false
            }
            .store(in: &cancellables)
    }
    
    func verifyPIN() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await UserService.shared.varifyPIN(pin: pinCode)
            if response.status == "OK"{
                print("Your verify PIN success")
                isMatchPin = true
                isUnlocked = true
                pinCode = "" // Clear on success
                fallbackpin = "" // Clear fallbackpin too
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't verify PIN.", message: error.localizedDescription)
            isMatchPin = false
            isUnlocked = false
            pinCode = "" // Clear on error
            fallbackpin = "" // Clear fallbackpin too
        }
        isLoading = false
    }
    
    // NEW: Verify old PIN before allowing update
    func verifyOldPIN() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await UserService.shared.varifyPIN(pin: oldPinCode)
            if response.status == "OK"{
                print("Old PIN verified successfully")
                isOldPinVerified = true
                // Don't clear oldPinCode on success - we need it for update API
                // But clear fallbackpin so new PIN entry starts fresh
                fallbackpin = ""
            }
        }catch{
            errorMessage = "Incorrect old PIN"
            NativeAlertManager.shared.showError(title: "Verification Failed", message: "The old PIN you entered is incorrect")
            isOldPinVerified = false
            
            // Add delay so user can see the error, then clear
            try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
            oldPinCode = "" // Clear on error after delay
            fallbackpin = "" // Clear fallbackpin too
            errorMessage = nil
        }
        isLoading = false
    }
    
    func createPIN() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await UserService.shared.createPIN(pin: pinCode, confirmPIN: pinCode)
            print("Status code: \(response.status ?? "")")
            if response.status == "OK"{
                print("Your create or update PIN success")
                isVerified = true
                isSetPinCode = true
                pinCode = "" // Clear on success
                fallbackpin = "" // Clear fallbackpin too
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't create or reset PIN.", message: error.localizedDescription)
            isVerified = false
            isSetPinCode = false
            pinCode = "" // Clear on error
            fallbackpin = "" // Clear fallbackpin too
        }
        isLoading = false
    }
    
    func updatePIN() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await UserService.shared.updatePIN(pin: oldPinCode, confirmPIN: pinCode)
            print("Status code: \(response.status ?? "")")
            if response.status == "OK"{
                print("Update PIN success")
                isVerified = true
                isSetPinCode = true
                // Reset unlock state so UI can properly update when new PIN is verified
//                isUnlocked = false
//                isMatchPin = false
                // Clear everything on success
                pinCode = ""
                oldPinCode = ""
                fallbackpin = ""
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't update PIN.", message: error.localizedDescription)
            isVerified = false
            isSetPinCode = false
            
            // Add delay so user can see the error, then clear
            try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
            // Clear everything on error after delay
            pinCode = ""
            oldPinCode = ""
            fallbackpin = ""
            errorMessage = nil
        }
        isLoading = false
    }
    
    func checkStatus() async{
        isLoading = true
        do{
            let response = try await UserService.shared.checkStatus()
            print("\(response.message ?? "")")
            if response.status == "OK"{
                hasPIN = true
            }
        }catch{
            errorMessage = error.localizedDescription
            print("error: \(error.localizedDescription)")
            hasPIN = false
        }
        isLoading = false
    }
    
    // FIXED: Add value based on current mode
    func addValue(_value: Int) {
        let maxLength = 6
        
        if currentMode == .oldPin {
            if oldPinCode.count < maxLength {
                oldPinCode += "\(_value)"
            }
        } else {
            if pinCode.count < maxLength {
                pinCode += "\(_value)"
            }
        }
        
        if fallbackpin.count < maxLength {
            fallbackpin += "\(_value)"
        }
    }
    
    // FIXED: Remove value based on current mode
    func removeValue() {
        if currentMode == .oldPin {
            if !oldPinCode.isEmpty {
                oldPinCode.removeLast()
            }
        } else {
            if !pinCode.isEmpty {
                pinCode.removeLast()
            }
        }
        
        if !fallbackpin.isEmpty {
            fallbackpin.removeLast()
        }
    }
    
    // NEW: Clear all PIN codes
    func clearPins() {
        pinCode = ""
        oldPinCode = ""
        fallbackpin = "" // CRITICAL: Must clear fallbackpin too
        errorMessage = nil
        isOldPinVerified = false
    }
    
    // REMOVED: UserDefaults methods for security reasons
    // PIN codes should NEVER be stored locally in plain text
    // The backend API handles all PIN storage and verification
    
    func resetPinState() {
        pinCode = ""
        oldPinCode = ""
        errorMessage = nil
        isVerified = false
        isMatchPin = false
        isSetPinCode = false
        isUnlocked = false
        isOldPinVerified = false
    }
}


