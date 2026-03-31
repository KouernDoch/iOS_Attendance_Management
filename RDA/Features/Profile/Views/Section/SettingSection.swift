import SwiftUI
struct SettingSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject private var profileViewModel: ProfileAdminViewModel
    @Binding var isShowChangeLanguage: Bool
    
    @StateObject var authViewModel: AuthViewModel = AuthViewModel()
    @ObservedObject private var userDefaultsManager = UserDefaultsManager.shared
    
    @State private var showConfirmAlert: Bool = false
    @State private var showPermissionAlert: Bool = false
    @State private var tempToggleValue: Bool = true
    @State private var showSheetScheme: Bool = false
    @State private var isSpecialDayEnabled: Bool = false
    @State private var showSpecialDaySheet: Bool = false
    @State private var isLoadingSpecialDay: Bool = false
    @State private var specialDaySubmissionSuccess: Bool = false
    @State private var pendingSpecialDayStatus: Bool = true // Track the status to submit
    
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.scenePhase) var scenePhase
    
    @State private var expandedSection: String? = nil
    @State private var expandedSectionStaff: String? = nil
    
    var body: some View {
        Section {
//            notificationToggle
            languageButton
//            changePasswordLink
            appearanceButton
//            if Authentication.shared.getRole() != "admin"{
//                pinCodeLink
//            }
            if authViewModel.getUserRole() == .admin {
                TimeSettingsSection(expandedSection: $expandedSection)
                TimeSettingsSectionStaff(expandedSectionStaff: $expandedSectionStaff)
                locationLink
                specialDay
                
            }
            
        } header: {
            sectionHeader
        }
        .listRowSeparator(.hidden)
        .listRowSpacing(8)
        .textCase(nil)
        .alert(
            languageManager.localizedString(forKey: "confirm"),
            isPresented: $showConfirmAlert
        ) {
            confirmAlertButtons
        } message: {
            confirmAlertMessage
        }
        .alert(
            languageManager.localizedString(forKey: "notifications_disabled"),
            isPresented: $showPermissionAlert
        ) {
            permissionAlertButtons
        } message: {
            permissionAlertMessage
        }
        .onAppear {
            userDefaultsManager.syncNotificationPermissionToToggle()
            loadSpecialDayStatus()
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                checkNotificationPermissionAndUpdateUI()
            }
        }
        .sheet(isPresented: $showSpecialDaySheet, onDismiss: {
            if !specialDaySubmissionSuccess {
                isSpecialDayEnabled = !pendingSpecialDayStatus
            }
            specialDaySubmissionSuccess = false
        }) {
            specialDayView(
                isSpecial: pendingSpecialDayStatus,
                onSuccess: {
                    specialDaySubmissionSuccess = true
                }
            )
            .environmentObject(languageManager)
        }
    }
    
    private var notificationToggle: some View {
        Toggle(isOn: Binding(
            get: { userDefaultsManager.isPushNotificationEnabled },
            set: { handleToggleChange($0) }
        )) {
            ListItem(
                icon: colorScheme == .dark ? "notification_white" : "notification",
                name: "push_notification",
                description: "allow_permission_to_get_more_information"
            )
            .environmentObject(LanguageManager.shared)
        }
        .tint(.prime)
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
        .onChange(of: userDefaultsManager.isPushNotificationEnabled) { oldValue, newValue in
            
        }
    }
    
    private var languageButton: some View {
            Button {
                isShowChangeLanguage = true
            } label: {
                    settingRow(
                        language: true,
                        icon: colorScheme == .dark ? "language_light" : "language",
                        name: "languages",
                        description: "choose_your_preferred_language"
                    )
            }
            .buttonStyle(PlainButtonStyle())
            .sheet(isPresented: $isShowChangeLanguage) {
                ChanngeLanguageItem()
            }
    }
    
    private var changePasswordLink: some View {
        NavigationLink {
            ChangePassword()
                .environmentObject(profileViewModel)
        } label: {
            settingRow(
                icon: colorScheme == .dark ? "key_light" : "key",
                name: "change_password",
                description: "You_can_change_your_current_password"
            )
        }
        .buttonStyle(CustomButtonStyle())
    }
    
    private var appearanceButton: some View {
        Button {
            showSheetScheme.toggle()
        } label: {
            settingRow(
                icon: colorScheme == .light ? "dark" : "light",
                name: "appearance",
                description: "appearance_description"
            )
        }
        .buttonStyle(CustomButtonStyle())
        .sheet(isPresented: $showSheetScheme) {
            ColorSchemePicker()
        }
    }
    
//    private var pinCodeLink: some View {
//        NavigationLink {
//            PINCodeForSetting()
//        } label: {
//            settingRow(
//                icon: colorScheme == .dark ? "keyPinCode" : "keyPinCodeBlack",
//                name: "set_new_pin",
//                description: "you_can_set_new_pin"
//            )
//        }
//        .buttonStyle(CustomButtonStyle())
//    }
    
    private var specialDay : some View {
        Toggle(isOn: Binding(
            get: { isSpecialDayEnabled },
            set: { handleSpecialDayToggle($0) }
        )) {
            ListItem(
                icon: "scope",
                name: "set_special",
                description: "change_special_schedule"
            )
            .environmentObject(LanguageManager.shared)
        }
        .tint(.prime)
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
        .disabled(isLoadingSpecialDay)
        .opacity(isLoadingSpecialDay ? 0.6 : 1)
    }
    
    private var locationLink: some View {
        NavigationLink {
            RealTimeSchoolView()
        } label: {
            settingRow(
                icon: "location.app",
                name: "set_location",
                description: "change_location"
            )
        }
        .buttonStyle(CustomButtonStyle())
    }
    
    private func settingRow(language: Bool = false ,icon: String, name: String, description: String) -> some View {
        HStack {
            ListItem(icon: icon, name: name, description: description)
            Spacer()
            if language {
                Image(getLanguageName(identifier: languageManager.currentLocale.identifier))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 24)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .opacity(0.5)
            }else{
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .opacity(0.5)
            }
        }
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
    }
    
    private var sectionHeader: some View {
        Text(languageManager.localizedString(forKey: "settings").capitalized)
            .font(.custom(
                languageManager.getFont(),
                size: UIFont.preferredFont(forTextStyle: .headline).pointSize
            ))
    }
    
    @ViewBuilder
    private var confirmAlertButtons: some View {
        Button(role: .destructive) {
            DispatchQueue.main.async {
                LocalNotificationManager.shared.cancelNotifications()
                self.userDefaultsManager.isPushNotificationEnabled = false
            }
            NotificationHelper.shared.openAppSettings()
        } label: {
            Text(languageManager.localizedString(forKey: "open_settings"))
                .font(.custom(
                    languageManager.getFont(),
                    size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
                ))
        }
        
        Button(role: .cancel) {
            userDefaultsManager.isPushNotificationEnabled = true
        } label: {
            Text(languageManager.localizedString(forKey: "cancel"))
                .font(.custom(
                    languageManager.getFont(),
                    size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
                ))
        }
    }
    
    private var confirmAlertMessage: some View {
        Text(languageManager.localizedString(forKey: "are_you_sure_you_want_to_disable_push_notifications"))
            .font(.custom(
                languageManager.getFont(),
                size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
            ))
    }
    
    @ViewBuilder
    private var permissionAlertButtons: some View {
        Button(role: .cancel) {
            userDefaultsManager.isPushNotificationEnabled = false
        } label: {
            Text(languageManager.localizedString(forKey: "cancel"))
                .font(.custom(
                    languageManager.getFont(),
                    size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
                ))
        }
        
        Button {
            // Open Settings - UI will update when user returns via scenePhase onChange
            NotificationHelper.shared.openAppSettings()
        } label: {
            Text(languageManager.localizedString(forKey: "open_settings"))
                .font(.custom(
                    languageManager.getFont(),
                    size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
                ))
        }
    }
    
    private var permissionAlertMessage: some View {
        Text(languageManager.localizedString(forKey: "notifications_disabled_message"))
            .font(.custom(
                languageManager.getFont(),
                size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
            ))
    }
    
    private func handleToggleChange(_ newValue: Bool) {
        if newValue {
            enableNotifications()
        } else {
            tempToggleValue = newValue
            showConfirmAlert = true
        }
    }
    
    private func enableNotifications() {
        NotificationHelper.shared.getPermissionStatus { status in
            DispatchQueue.main.async {
                if status.isGranted {
                    print("Already authorized - scheduling reminders")
                    LocalNotificationManager.shared.scheduleReminders()
                    self.userDefaultsManager.isPushNotificationEnabled = true
                } else if status.canRequestPermission {
                    print("❔ Requesting notification permission...")
                    NotificationHelper.shared.requestPermission { granted, _ in
                        DispatchQueue.main.async {
                            if granted {
                                print("Permission granted - scheduling reminders")
                                LocalNotificationManager.shared.scheduleReminders()
                                self.userDefaultsManager.isPushNotificationEnabled = true
                            } else {
                                print("Permission denied")
                                self.userDefaultsManager.isPushNotificationEnabled = false
                                self.showPermissionAlert = true
                            }
                        }
                    }
                } else if status.needsSettings {
                    print("Permission previously denied - showing Settings alert")
                    self.userDefaultsManager.isPushNotificationEnabled = false
                    self.showPermissionAlert = true
                }
            }
        }
    }
    
    // Check notification permission when app becomes active (after returning from Settings)
    private func checkNotificationPermissionAndUpdateUI() {
        NotificationHelper.shared.getPermissionStatus { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .provisional, .ephemeral:
                    // Permission is granted - update toggle if needed
                    if !self.userDefaultsManager.isPushNotificationEnabled {
                        print("Permission granted in Settings - enabling notifications")
                        self.userDefaultsManager.isPushNotificationEnabled = true
                        LocalNotificationManager.shared.scheduleReminders()
                    }
                case .denied:
                    // Permission is denied - ensure toggle is off
                    if self.userDefaultsManager.isPushNotificationEnabled {
                        print("Permission denied in Settings - disabling notifications")
                        self.userDefaultsManager.isPushNotificationEnabled = false
                        LocalNotificationManager.shared.cancelNotifications()
                    }
                case .notDetermined:
                    // Permission not determined - keep current state
                    print("Permission not determined")
                }
            }
        }
    }
    
    // Load special day status from API
    private func loadSpecialDayStatus() {
        guard authViewModel.getUserRole() == .admin else { return }
        
        isLoadingSpecialDay = true
        Task {
            do {
                let response = try await UserService.shared.getSpacial()
                await MainActor.run {
                    isSpecialDayEnabled = !response.payload.isEmpty && response.payload.lowercased() != "false"
                    isLoadingSpecialDay = false
                }
            } catch {
                await MainActor.run {
                    print("Error loading special day status: \(error.localizedDescription)")
                    isSpecialDayEnabled = false
                    isLoadingSpecialDay = false
                }
            }
        }
    }
    
    private func handleSpecialDayToggle(_ newValue: Bool) {
        pendingSpecialDayStatus = newValue
        isSpecialDayEnabled = newValue
        showSpecialDaySheet = true
    }
}

#Preview {
    ProfileStudentView()
        .environmentObject(LanguageManager.shared)
}
import Foundation
import SwiftUI
import UserNotifications

enum NotificationPermissionStatus {
    case authorized
    case denied
    case notDetermined
    case provisional
    case ephemeral
    
    var isGranted: Bool {
        switch self {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied, .notDetermined:
            return false
        }
    }
    
    var canRequestPermission: Bool {
        return self == .notDetermined
    }
    
    var needsSettings: Bool {
        return self == .denied
    }
}

struct NotificationPermissionAlert: ViewModifier {
    @Binding var isPresented: Bool
    var onOpenSettings: (() -> Void)?
    
    func body(content: Content) -> some View {
        content
            .alert(LanguageManager.shared.localizedString(forKey: "notifications_disabled"), isPresented: $isPresented) {
                Button(LanguageManager.shared.localizedString(forKey: "cancel"), role: .cancel) { }
                Button(LanguageManager.shared.localizedString(forKey: "open_settings")) {
                    NotificationHelper.shared.openAppSettings()
                    onOpenSettings?()
                }
            } message: {
                Text(LanguageManager.shared.localizedString(forKey: "notifications_disabled_message"))
            }
    }
}

extension View {
    func notificationPermissionAlert(
        isPresented: Binding<Bool>,
        onOpenSettings: (() -> Void)? = nil
    ) -> some View {
        modifier(NotificationPermissionAlert(isPresented: isPresented, onOpenSettings: onOpenSettings))
    }
}

class NotificationToggleHandler: ObservableObject {
    @Published var showPermissionAlert = false
    
    private let onSchedule: () -> Void
    private let onCancel: () -> Void
    
    init(onSchedule: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.onSchedule = onSchedule
        self.onCancel = onCancel
    }
    
    func handleToggleChange(
        newValue: Bool,
        currentValue: Binding<Bool>,
        completion: ((Bool) -> Void)? = nil
    ) {
        if newValue {
            NotificationHelper.shared.getPermissionStatus { status in
                if status.isGranted {
                    print("Already authorized - scheduling")
                    self.onSchedule()
                    completion?(true)
                } else if status.canRequestPermission {
                    print("❔ Requesting permission...")
                    NotificationHelper.shared.requestPermission { granted, newStatus in
                        if granted {
                            print("Permission granted - scheduling")
                            self.onSchedule()
                            currentValue.wrappedValue = true
                            completion?(true)
                        } else {
                            print("Permission denied")
                            currentValue.wrappedValue = false
                            self.showPermissionAlert = true
                            completion?(false)
                        }
                    }
                } else if status.needsSettings {
                    print("Permission denied - needs Settings")
                    currentValue.wrappedValue = false
                    self.showPermissionAlert = true
                    completion?(false)
                }
            }
        } else {
            print("Disabling notifications")
            self.onCancel()
            completion?(true)
        }
    }
}
struct specialDayView: View {
    @StateObject var spacialDayViewMode = SpacialDayViewMode()
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var languageManager: LanguageManager
    @State private var textEditorHeight: CGFloat = 100
    @FocusState private var isTextEditorFocused: Bool
    let isSpecial: Bool // Whether to enable (true) or disable (false) special day
    var onSuccess: (() -> Void)?
    
    private let initialHeight: CGFloat = 100
    private let lineHeight: CGFloat = 24
    private let maxHeight: CGFloat = 670
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16){
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $spacialDayViewMode.message)
                        .focused($isTextEditorFocused)
                        .scrollContentBackground(.hidden)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                        .frame(height: min(textEditorHeight, maxHeight))
                        .padding(12)
                        .background(Color.clear)
                        .onChange(of: spacialDayViewMode.message) { oldValue, newValue in
                            updateTextEditorHeight(for: newValue)
                        }
                    
                    if spacialDayViewMode.message.isEmpty {
                        Text(isSpecial 
                            ? languageManager.localizedString(forKey: "enter_message")
                            : languageManager.localizedString(forKey: "enter_disable_message"))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            .foregroundColor(.gray.opacity(0.6))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 20)
                            .allowsHitTesting(false)
                    }
                }
                .background(Color.whi)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isTextEditorFocused 
                                ? Color.prime.opacity(0.8) 
                                : (colorScheme == .dark ? Color.gray.opacity(0.2) : Color.gray.opacity(0.2)),
                            lineWidth: isTextEditorFocused ? 2 : 1.5
                        )
                }
                .background(colorScheme == .dark ? Color.clear : Color.white)
                .cornerRadius(16)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: textEditorHeight)
                .animation(.easeInOut(duration: 0.2), value: isTextEditorFocused)
                
                PrimaryButton(title: languageManager.localizedString(forKey: "submit_special_day"), action: {
                    Task{
                        await spacialDayViewMode.sumitSpecial(
                            message: spacialDayViewMode.message,
                            isSpecial: isSpecial,
                            languageManager: languageManager,
                            onSuccess: {
                                dismiss()
                                onSuccess?()
                            }
                        )
                    }
                })
//                .opacity(spacialDayViewMode.isLoading || (isSpecial && spacialDayViewMode.message.isEmpty) || spacialDayViewMode.message.isEmpty  ? 0.7 : 1)
//                .disabled(spacialDayViewMode.isLoading || (isSpecial && spacialDayViewMode.message.isEmpty) || spacialDayViewMode.message.isEmpty)
                Spacer()
            }
            .padding([.horizontal, .top])
            .navigationTitle(languageManager.localizedString(forKey: "set_special_day"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString(forKey: "cancel")) {
                        dismiss()
                    }
                }
            }
            .onTapGesture{
                isTextEditorFocused = false
                self.hideKeyboard()
            }
        }
    }
    
    private func updateTextEditorHeight(for text: String) {
        let lines = text.isEmpty ? 1 : max(1, text.components(separatedBy: .newlines).count)
        
        let textWithoutNewlines = text.replacingOccurrences(of: "\n", with: " ")
        let estimatedWrappedLines = max(1, Int(ceil(Double(textWithoutNewlines.count) / 40.0)))
        let totalLines = max(lines, estimatedWrappedLines)
        
        let estimatedHeight = max(initialHeight, CGFloat(totalLines) * lineHeight + 32)
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            textEditorHeight = min(estimatedHeight, maxHeight)
        }
    }
}

@MainActor
class SpacialDayViewMode: ObservableObject{
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var message = ""
    
    func sumitSpecial(message: String, isSpecial: Bool, languageManager: LanguageManager, onSuccess: (() -> Void)? = nil) async{
        do{
            errorMessage = nil
            isLoading = true
            self.message = ""
            _ = try await UserService.shared.submitSpacial(message: message, isSpecial: isSpecial)
            
            let successMessage = isSpecial 
                ? languageManager.localizedString(forKey: "special_day_success_message")
                : languageManager.localizedString(forKey: "special_day_disabled_message")
            
            NativeAlertManager.shared.showSuccess(
                title: languageManager.localizedString(forKey: "success"),
                message: successMessage
            )
            isLoading = false
            onSuccess?()
        }catch{
            isLoading = false
            errorMessage = error.localizedDescription
            let errorMsg = error.localizedDescription.isEmpty
                ? languageManager.localizedString(forKey: "special_day_error_message")
                : error.localizedDescription
            NativeAlertManager.shared.showError(
                title: languageManager.localizedString(forKey: "Error"),
                message: errorMsg
            )
            print("Error submitting special day: \(error)")
        }
    }
    
    func getSpecialDay(languageManager: LanguageManager) async{
        do{
            errorMessage = nil
            isLoading = true
            _ = try await UserService.shared.getSpacial()
            
            NativeAlertManager.shared.showSuccess(
                title: languageManager.localizedString(forKey: "success"),
                message: languageManager.localizedString(forKey: "special_day_success_message")
            )
        }catch{
            isLoading = false
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(
                title: languageManager.localizedString(forKey: "Error"),
                message: languageManager.localizedString(forKey: "special_day_error_message")
            )
        }
        isLoading = false
    }
}
