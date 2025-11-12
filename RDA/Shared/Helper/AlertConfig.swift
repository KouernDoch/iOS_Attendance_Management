//import SwiftUI
//struct AlertConfig: Identifiable {
//    let id = UUID()
//    let title: String
//    let message: String
//    let type: AlertType
//    let primaryButton: AlertButton?
//    let secondaryButton: AlertButton?
//    
//    enum AlertType {
//        case success
//        case error
//        case warning
//        case info
//        case question
//        
//        var icon: String {
//            switch self {
//            case .success: return "checkmark.circle.fill"
//            case .error: return "xmark.circle.fill"
//            case .warning: return "exclamationmark.triangle.fill"
//            case .info: return "info.circle.fill"
//            case .question: return "questionmark.circle.fill"
//            }
//        }
//        
//        var color: Color {
//            switch self {
//            case .success: return .green
//            case .error: return .red
//            case .warning: return .orange
//            case .info: return .blue
//            case .question: return .purple
//            }
//        }
//    }
//    
//    struct AlertButton {
//        let title: String
//        let action: () -> Void
//        let role: ButtonRole?
//        
//        init(title: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
//            self.title = title
//            self.action = action
//            self.role = role
//        }
//    }
//    
//    // Convenience initializers
//    static func success(
//        title: String,
//        message: String,
//        primaryButton: AlertButton? = AlertButton(title: "OK", action: {})
//    ) -> AlertConfig {
//        AlertConfig(title: title, message: message, type: .success, primaryButton: primaryButton, secondaryButton: nil)
//    }
//    
//    static func error(
//        title: String,
//        message: String,
//        primaryButton: AlertButton? = AlertButton(title: "OK", action: {})
//    ) -> AlertConfig {
//        AlertConfig(title: title, message: message, type: .error, primaryButton: primaryButton, secondaryButton: nil)
//    }
//    
//    static func warning(
//        title: String,
//        message: String,
//        primaryButton: AlertButton,
//        secondaryButton: AlertButton? = nil
//    ) -> AlertConfig {
//        AlertConfig(title: title, message: message, type: .warning, primaryButton: primaryButton, secondaryButton: secondaryButton)
//    }
//    
//    static func confirmation(
//        title: String,
//        message: String,
//        confirmButton: AlertButton,
//        cancelButton: AlertButton? = AlertButton(title: "Cancel", role: .cancel, action: {})
//    ) -> AlertConfig {
//        AlertConfig(title: title, message: message, type: .question, primaryButton: confirmButton, secondaryButton: cancelButton)
//    }
//}
//
//// MARK: - Alert Manager
//class AlertManager: ObservableObject {
//    @Published var currentAlert: AlertConfig?
//    
//    static let shared = AlertManager()
//    
//    private init() {}
//    
//    func show(_ alert: AlertConfig) {
//        currentAlert = alert
//    }
//    
//    func dismiss() {
//        currentAlert = nil
//    }
//}
//
//// MARK: - Custom Alert View
//struct CustomAlertView_: View {
//    let config: AlertConfig
//    let dismiss: () -> Void
//    @State private var scale: CGFloat = 0.8
//    @State private var opacity: Double = 0
//    
//    var body: some View {
//        ZStack {
//            // Background overlay
//            Color.black.opacity(0.4)
//                .ignoresSafeArea()
//                .onTapGesture {
//                    if config.primaryButton == nil && config.secondaryButton == nil {
//                        dismissWithAnimation()
//                    }
//                }
//            
//            // Alert content
//            VStack(spacing: 0) {
//                // Icon
//                Image(systemName: config.type.icon)
//                    .font(.system(size: 50, weight: .medium))
//                    .foregroundColor(config.type.color)
//                    .padding(.top, 30)
//                    .padding(.bottom, 20)
//                
//                // Title
//                Text(config.title)
//                    .font(.system(size: 18, weight: .semibold))
//                    .multilineTextAlignment(.center)
//                    .padding(.horizontal, 20)
//                
//                // Message
//                Text(config.message)
//                    .font(.system(size: 15))
//                    .foregroundColor(.secondary)
//                    .multilineTextAlignment(.center)
//                    .padding(.horizontal, 20)
//                    .padding(.top, 8)
//                    .padding(.bottom, 25)
//                
//                // Buttons
//                VStack(spacing: 0) {
//                    Divider()
//                    
//                    if let primary = config.primaryButton, let secondary = config.secondaryButton {
//                        // Two buttons side by side
//                        HStack(spacing: 0) {
//                            alertButton(secondary, isPrimary: false)
//                            Divider()
//                                .frame(width: 1)
//                            alertButton(primary, isPrimary: true)
//                        }
//                        .frame(height: 50)
//                    } else if let primary = config.primaryButton {
//                        // Single button
//                        alertButton(primary, isPrimary: true)
//                            .frame(height: 50)
//                    } else {
//                        // No buttons, auto-dismiss
//                        EmptyView()
//                    }
//                }
//            }
//            .frame(width: 280)
//            .background(Color(UIColor.systemBackground))
//            .cornerRadius(16)
//            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
//            .scaleEffect(scale)
//            .opacity(opacity)
//        }
//        .onAppear {
//            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//                scale = 1.0
//                opacity = 1.0
//            }
//        }
//    }
//    
//    private func alertButton(_ button: AlertConfig.AlertButton, isPrimary: Bool) -> some View {
//        Button(action: {
//            dismissWithAnimation()
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
//                button.action()
//            }
//        }) {
//            Text(button.title)
//                .font(.system(size: 17, weight: isPrimary ? .semibold : .regular))
//                .foregroundColor(buttonColor(for: button, isPrimary: isPrimary))
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .contentShape(Rectangle())
//        }
//        .buttonStyle(.plain)
//    }
//    
//    private func buttonColor(for button: AlertConfig.AlertButton, isPrimary: Bool) -> Color {
//        if button.role == .destructive {
//            return .red
//        } else if button.role == .cancel {
//            return .secondary
//        } else if isPrimary {
//            return config.type.color
//        } else {
//            return .primary
//        }
//    }
//    
//    private func dismissWithAnimation() {
//        withAnimation(.easeOut(duration: 0.2)) {
//            scale = 0.8
//            opacity = 0
//        }
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
//            dismiss()
//        }
//    }
//}
//
//// MARK: - View Extension
//extension View {
//    func customAlert(alert: Binding<AlertConfig?>) -> some View {
//        ZStack {
//            self
//            
//            if let alertConfig = alert.wrappedValue {
//                CustomAlertView_(config: alertConfig) {
//                    alert.wrappedValue = nil
//                }
//                .transition(.opacity)
//                .zIndex(999)
//            }
//        }
//    }
//}
//
//// MARK: - Usage Example
//struct ContentView: View {
//    @StateObject private var alertManager = AlertManager.shared
//    
//    var body: some View {
//        NavigationView {
//            ScrollView {
//                VStack(spacing: 20) {
//                    Button("Show Success Alert") {
//                        alertManager.show(
//                            .success(
//                                title: "Success!",
//                                message: "Your changes have been saved successfully."
//                            )
//                        )
//                    }
//                    .buttonStyle(.borderedProminent)
//                    
//                    Button("Show Error Alert") {
//                        alertManager.show(
//                            .error(
//                                title: "Error",
//                                message: "Something went wrong. Please try again."
//                            )
//                        )
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .tint(.red)
//                    
//                    Button("Show Warning") {
//                        alertManager.show(
//                            .warning(
//                                title: "Warning",
//                                message: "This action cannot be undone.",
//                                primaryButton: .init(title: "Continue", action: {
//                                    print("Continued")
//                                }),
//                                secondaryButton: .init(title: "Cancel", role: .cancel, action: {})
//                            )
//                        )
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .tint(.orange)
//                    
//                    Button("Show Confirmation") {
//                        alertManager.show(
//                            .confirmation(
//                                title: "Delete Account",
//                                message: "Are you sure you want to delete your account? This action cannot be undone.",
//                                confirmButton: .init(title: "Delete", role: .destructive, action: {
//                                    print("Account deleted")
//                                })
//                            )
//                        )
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .tint(.purple)
//                }
//                .padding()
//            }
//            .navigationTitle("Alert Examples")
//        }
//        .customAlert(alert: $alertManager.currentAlert)
//    }
//}
//
//#Preview {
//    ContentView()
//}
