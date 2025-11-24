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
//    
//    private var cancellables = Set<AnyCancellable>()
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
//    }
//    
//    func verifyPIN() async {
//        isLoading = true
//        do {
//            let response = try await UserService.shared.varifyPIN(pin: pinCode)
//            if response.status == "OK"{
//                print("Your verify PIN success")
//                isMatchPin = true
//                isUnlocked = true
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            NativeAlertManager.shared.showError(title: "Can't verify PIN.", message: error.localizedDescription)
//            isMatchPin = false
//            isUnlocked = false
//        }
//        isLoading = false
//        
//    }
//    func createPIN() async {
//        isLoading = true
//        do {
//            let response = try await UserService.shared.createPIN(pin: pinCode, confirmPIN: pinCode)
//            print("Status code: \(response.status ?? "")")
//            if response.status == "OK"{
//                print("Your create or update PIN success")
//                isVerified = true
//                isSetPinCode = true
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            NativeAlertManager.shared.showError(title: "Can't create or reset PIN.", message: error.localizedDescription)
//            isVerified = false
//            isSetPinCode = false
//        }
//        isLoading = false
//        
//    }
//    
//    func updatePIN() async {
//        isLoading = true
//        do {
//            let response = try await UserService.shared.updatePIN(pin: oldPinCode, confirmPIN: pinCode)
//            print("Status code: \(response.status ?? "")")
//            if response.status == "OK"{
//                print("Update PIN success")
//                isVerified = true
//                isSetPinCode = true
//            }
//        }catch{
//            errorMessage = error.localizedDescription
//            NativeAlertManager.shared.showError(title: "Can't create or reset PIN.", message: error.localizedDescription)
//            isVerified = false
//            isSetPinCode = false
//        }
//        isLoading = false
//        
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
//            print("eror: \(error.localizedDescription)")
//            hasPIN = false
//        }
//        isLoading = false
//    }
//    
//    
//    func addValue(_value: Int) {
//        let maxLength = 6
//        if pinCode.count < maxLength {
//            pinCode += "\(_value)"
//        }
//        if fallbackpin.count < maxLength {
//            fallbackpin += "\(_value)"
//        }
//    }
//    
//    func removeValue() {
//        if !pinCode.isEmpty {
//            pinCode.removeLast()
//        }
//        if !fallbackpin.isEmpty {
//            fallbackpin.removeLast()
//        }
//    }
//    
//    func reset() {
//        UserDefaults.standard.removeObject(forKey: "pinCode")
//    }
//    
//    func savePinCode() {
//        UserDefaults.standard.set(pinCode, forKey: "pinCode")
//    }
//    
//    func getPinCode() -> String? {
//        return UserDefaults.standard.string(forKey: "pinCode")
//    }
//}

// MARK: - View Model (PinCodeViewModel.swift)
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
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't verify PIN.", message: error.localizedDescription)
            isMatchPin = false
            isUnlocked = false
            pinCode = "" // Clear on error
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
            }
        }catch{
            errorMessage = "Incorrect old PIN"
            NativeAlertManager.shared.showError(title: "Verification Failed", message: "The old PIN you entered is incorrect")
            isOldPinVerified = false
            oldPinCode = "" // Clear on error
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
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't create or reset PIN.", message: error.localizedDescription)
            isVerified = false
            isSetPinCode = false
            pinCode = "" // Clear on error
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
            }
        }catch{
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Can't update PIN.", message: error.localizedDescription)
            isVerified = false
            isSetPinCode = false
            pinCode = "" // Clear on error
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
        errorMessage = nil
        isOldPinVerified = false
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

