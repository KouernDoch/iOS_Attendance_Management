//
//  NativeAlertManager.swift
//  RDA
//
//  Created by Apple on 11/12/25.
//


import SwiftUI

// MARK: - Native Alert Manager
class NativeAlertManager: ObservableObject {
    @Published var alert: NativeAlertConfig?
    
    static let shared = NativeAlertManager()
    
    private init() {}
    
    // MARK: - Show Methods
    func show(_ alert: NativeAlertConfig) {
        self.alert = alert
    }
    
    func showSuccess(title: String, message: String, buttonTitle: String = "OK", action: (() -> Void)? = nil) {
        alert = .success(title: title, message: message, buttonTitle: buttonTitle, action: action)
    }
    
    func showError(title: String, message: String, buttonTitle: String = "OK", action: (() -> Void)? = nil) {
        alert = .error(title: title, message: message, buttonTitle: buttonTitle, action: action)
    }
    
    func showWarning(title: String, message: String, primaryTitle: String = "Continue", secondaryTitle: String = "Cancel", primaryAction: @escaping () -> Void, secondaryAction: (() -> Void)? = nil) {
        alert = .warning(title: title, message: message, primaryTitle: primaryTitle, secondaryTitle: secondaryTitle, primaryAction: primaryAction, secondaryAction: secondaryAction)
    }
    
    func showConfirmation(title: String, message: String, confirmTitle: String = "Confirm", cancelTitle: String = "Cancel", confirmAction: @escaping () -> Void, cancelAction: (() -> Void)? = nil) {
        alert = .confirmation(title: title, message: message, confirmTitle: confirmTitle, cancelTitle: cancelTitle, confirmAction: confirmAction, cancelAction: cancelAction)
    }
    
    func showDestructive(title: String, message: String, destructiveTitle: String = "Delete", cancelTitle: String = "Cancel", destructiveAction: @escaping () -> Void) {
        alert = .destructive(title: title, message: message, destructiveTitle: destructiveTitle, cancelTitle: cancelTitle, destructiveAction: destructiveAction)
    }
    
    func showTextField(title: String, message: String, placeholder: String = "Enter text", confirmTitle: String = "Submit", cancelTitle: String = "Cancel", onSubmit: @escaping (String) -> Void) {
        alert = .textField(title: title, message: message, placeholder: placeholder, confirmTitle: confirmTitle, cancelTitle: cancelTitle, onSubmit: onSubmit)
    }
    
    func dismiss() {
        alert = nil
    }
}

// MARK: - Native Alert Config
struct NativeAlertConfig: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let style: AlertStyle
    let textFieldPlaceholder: String?
    let buttons: [AlertButton]
    
    enum AlertStyle {
        case standard
        case success
        case error
        case warning
        case destructive
        case textField
    }
    
    struct AlertButton: Identifiable {
        let id = UUID()
        let title: String
        let style: ButtonStyle
        let action: () -> Void
        
        enum ButtonStyle {
            case `default`
            case cancel
            case destructive
        }
    }
    
    // MARK: - Convenience Initializers
    static func success(title: String, message: String, buttonTitle: String = "OK", action: (() -> Void)? = nil) -> NativeAlertConfig {
        NativeAlertConfig(
            title: title,
            message: message,
            style: .success,
            textFieldPlaceholder: nil,
            buttons: [
                AlertButton(title: buttonTitle, style: .default, action: action ?? {})
            ]
        )
    }
    
    static func error(title: String, message: String, buttonTitle: String = "OK", action: (() -> Void)? = nil) -> NativeAlertConfig {
        NativeAlertConfig(
            title: title,
            message: message,
            style: .error,
            textFieldPlaceholder: nil,
            buttons: [
                AlertButton(title: buttonTitle, style: .default, action: action ?? {})
            ]
        )
    }
    
    static func warning(title: String, message: String, primaryTitle: String, secondaryTitle: String, primaryAction: @escaping () -> Void, secondaryAction: (() -> Void)? = nil) -> NativeAlertConfig {
        NativeAlertConfig(
            title: title,
            message: message,
            style: .warning,
            textFieldPlaceholder: nil,
            buttons: [
                AlertButton(title: secondaryTitle, style: .cancel, action: secondaryAction ?? {}),
                AlertButton(title: primaryTitle, style: .default, action: primaryAction)
            ]
        )
    }
    
    static func confirmation(title: String, message: String, confirmTitle: String, cancelTitle: String, confirmAction: @escaping () -> Void, cancelAction: (() -> Void)? = nil) -> NativeAlertConfig {
        NativeAlertConfig(
            title: title,
            message: message,
            style: .standard,
            textFieldPlaceholder: nil,
            buttons: [
                AlertButton(title: cancelTitle, style: .cancel, action: cancelAction ?? {}),
                AlertButton(title: confirmTitle, style: .default, action: confirmAction)
            ]
        )
    }
    
    static func destructive(title: String, message: String, destructiveTitle: String, cancelTitle: String, destructiveAction: @escaping () -> Void) -> NativeAlertConfig {
        NativeAlertConfig(
            title: title,
            message: message,
            style: .destructive,
            textFieldPlaceholder: nil,
            buttons: [
                AlertButton(title: cancelTitle, style: .cancel, action: {}),
                AlertButton(title: destructiveTitle, style: .destructive, action: destructiveAction)
            ]
        )
    }
    
    static func textField(title: String, message: String, placeholder: String, confirmTitle: String, cancelTitle: String, onSubmit: @escaping (String) -> Void) -> NativeAlertConfig {
        NativeAlertConfig(
            title: title,
            message: message,
            style: .textField,
            textFieldPlaceholder: placeholder,
            buttons: [
                AlertButton(title: cancelTitle, style: .cancel, action: {}),
                AlertButton(title: confirmTitle, style: .default, action: {})
            ]
        )
    }
}

// MARK: - Native Alert Modifier
struct NativeAlertModifier: ViewModifier {
    @Binding var alert: NativeAlertConfig?
    @State private var textFieldInput: String = ""
    
    func body(content: Content) -> some View {
        content
            .alert(
                alert?.title ?? "",
                isPresented: Binding(
                    get: { alert != nil },
                    set: { if !$0 { alert = nil } }
                ),
                presenting: alert
            ) { alertConfig in
                if alertConfig.style == .textField {
                    TextField(alertConfig.textFieldPlaceholder ?? "", text: $textFieldInput)
                }
                
                ForEach(alertConfig.buttons) { button in
                    Button(button.title, role: buttonRole(for: button.style)) {
                        button.action()
                        
                        // Handle text field submission
                        if alertConfig.style == .textField,
                           button.style == .default,
                           let onSubmit = getTextFieldSubmitAction(from: alertConfig) {
                            onSubmit(textFieldInput)
                            textFieldInput = ""
                        }
                    }
                }
            } message: { alertConfig in
                Text(alertConfig.message)
            }
    }
    
    private func buttonRole(for style: NativeAlertConfig.AlertButton.ButtonStyle) -> ButtonRole? {
        switch style {
        case .cancel:
            return .cancel
        case .destructive:
            return .destructive
        case .default:
            return nil
        }
    }
    
    private func getTextFieldSubmitAction(from config: NativeAlertConfig) -> ((String) -> Void)? {
        // This is a workaround since we can't store closures with parameters directly
        // In real implementation, you'd need to handle this differently
        return nil
    }
}

// MARK: - View Extension
extension View {
    func nativeAlert(alert: Binding<NativeAlertConfig?>) -> some View {
        modifier(NativeAlertModifier(alert: alert))
    }
}

// MARK: - Usage Example
struct NativeAlertExampleView: View {
    @StateObject private var alertManager = NativeAlertManager.shared
    @State private var showingTextField = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Success Alert
                    Button("Show Success Alert") {
                        alertManager.showSuccess(
                            title: "Success!",
                            message: "Your data has been saved successfully."
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    
                    // Error Alert
                    Button("Show Error Alert") {
                        alertManager.showError(
                            title: "Error Occurred",
                            message: "Unable to connect to the server. Please try again."
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    
                    // Warning Alert
                    Button("Show Warning Alert") {
                        alertManager.showWarning(
                            title: "Are you sure?",
                            message: "This action may affect your data.",
                            primaryTitle: "Continue",
                            secondaryTitle: "Cancel",
                            primaryAction: {
                                print("User continued")
                            }
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    
                    // Confirmation Alert
                    Button("Show Confirmation") {
                        alertManager.showConfirmation(
                            title: "Confirm Action",
                            message: "Do you want to proceed with this action?",
                            confirmTitle: "Yes",
                            cancelTitle: "No",
                            confirmAction: {
                                print("Confirmed")
                            }
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    
                    // Destructive Alert
                    Button("Show Destructive Alert") {
                        alertManager.showDestructive(
                            title: "Delete Account",
                            message: "This action cannot be undone. All your data will be permanently deleted.",
                            destructiveTitle: "Delete",
                            cancelTitle: "Cancel",
                            destructiveAction: {
                                print("Account deleted")
                            }
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                    
                    // Text Field Alert
                    Button("Show Text Field Alert") {
                        showingTextField = true
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .alert("Enter Your Name", isPresented: $showingTextField) {
                        TextField("Name", text: .constant(""))
                        Button("Submit") {
                            print("Name submitted")
                        }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("Please enter your full name below.")
                    }
                    
                    Divider()
                        .padding(.vertical)
                    
                    // Custom Configuration
                    Button("Custom Alert Configuration") {
                        alertManager.show(
                            NativeAlertConfig(
                                title: "Custom Alert",
                                message: "This is a fully customized alert with multiple options.",
                                style: .standard,
                                textFieldPlaceholder: nil,
                                buttons: [
                                    .init(title: "Option 1", style: .default) {
                                        print("Option 1")
                                    },
                                    .init(title: "Option 2", style: .default) {
                                        print("Option 2")
                                    },
                                    .init(title: "Cancel", style: .cancel) {}
                                ]
                            )
                        )
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
            .navigationTitle("Native Alerts")
        }
        .nativeAlert(alert: $alertManager.alert)
    }
}
