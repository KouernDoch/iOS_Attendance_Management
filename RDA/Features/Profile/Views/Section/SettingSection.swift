import SwiftUI
struct SettingSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var isShowChangeLanguage: Bool
    
    @StateObject var authViewModel: AuthViewModel = AuthViewModel()
    @ObservedObject private var userDefaultsManager = UserDefaultsManager.shared
    
    @State private var showConfirmAlert: Bool = false
    @State private var showPermissionAlert: Bool = false
    @State private var tempToggleValue: Bool = true
    @State private var showSheetScheme: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Section {
            notificationToggle
            languageButton
            changePasswordLink
            appearanceButton
            pinCodeLink
            
            if authViewModel.getUserRole() == .admin {
                locationLink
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
            "Notifications Disabled",
            isPresented: $showPermissionAlert
        ) {
            permissionAlertButtons
        } message: {
            permissionAlertMessage
        }
        .onAppear {
            userDefaultsManager.syncNotificationPermissionToToggle()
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
        .background(Color.whi)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
        }
    }
    
    private var languageButton: some View {
        Button {
            isShowChangeLanguage = true
        } label: {
            HStack {
                ListItem(
                    icon: colorScheme == .dark ? "language_light" : "language",
                    name: "languages",
                    description: "choose_your_preferred_language"
                )
                Spacer()
                languageIndicator
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding()
        .background(Color.whi)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
        }
        .sheet(isPresented: $isShowChangeLanguage) {
            ChanngeLanguageItem()
        }
    }
    
    private var languageIndicator: some View {
        HStack {
            Image(getLanguageName(identifier: languageManager.currentLocale.identifier))
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
            Image(systemName: "chevron.right")
                .font(.caption)
                .opacity(0.5)
        }
    }
    
    private var changePasswordLink: some View {
        NavigationLink {
            ChangePassword()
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
    
    private var pinCodeLink: some View {
        NavigationLink {
            PINCodeForSetting()
        } label: {
            settingRow(
                icon: colorScheme == .dark ? "keyPinCode" : "keyPinCodeBlack",
                name: "set_new_pin",
                description: "you_can_set_new_pin"
            )
        }
        .buttonStyle(CustomButtonStyle())
    }
    
    private var locationLink: some View {
        NavigationLink {
            RealTimeSchoolView()
        } label: {
            settingRow(
                icon: "location.app",
                name: "Set Location",
                description: "Change location"
            )
        }
        .buttonStyle(CustomButtonStyle())
    }
    
    private func settingRow(icon: String, name: String, description: String) -> some View {
        HStack {
            ListItem(icon: icon, name: name, description: description)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .opacity(0.5)
        }
        .padding()
        .background(Color.whi)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
        }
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
            LocalNotificationManager.shared.cancelNotifications()
            userDefaultsManager.isPushNotificationEnabled = false
        } label: {
            Text(languageManager.localizedString(forKey: "ok"))
                .font(.custom(
                    languageManager.getFont(),
                    size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
                ))
        }
        
        Button(role: .cancel) {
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
            NotificationHelper.shared.openAppSettings()
        } label: {
            Text("Open Settings")
                .font(.custom(
                    languageManager.getFont(),
                    size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize
                ))
        }
    }
    
    private var permissionAlertMessage: some View {
        Text("Notifications are disabled for this app. Please enable them in Settings to receive reminders.")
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
            if status.isGranted {
                print("Already authorized - scheduling reminders")
                LocalNotificationManager.shared.scheduleReminders()
                userDefaultsManager.isPushNotificationEnabled = true
            } else if status.canRequestPermission {
                print("❔ Requesting notification permission...")
                NotificationHelper.shared.requestPermission { granted, _ in
                    if granted {
                        print("Permission granted - scheduling reminders")
                        LocalNotificationManager.shared.scheduleReminders()
                        userDefaultsManager.isPushNotificationEnabled = true
                    } else {
                        print("Permission denied")
                        userDefaultsManager.isPushNotificationEnabled = false
                        showPermissionAlert = true
                    }
                }
            } else if status.needsSettings {
                print("Permission previously denied - showing Settings alert")
                userDefaultsManager.isPushNotificationEnabled = false
                showPermissionAlert = true
            }
        }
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

class NotificationHelper {
    static let shared = NotificationHelper()
    
    private init() {}
    
    func getPermissionStatus(completion: @escaping (NotificationPermissionStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                let status: NotificationPermissionStatus
                switch settings.authorizationStatus {
                case .authorized:
                    status = .authorized
                case .denied:
                    status = .denied
                case .notDetermined:
                    status = .notDetermined
                case .provisional:
                    status = .provisional
                case .ephemeral:
                    status = .ephemeral
                @unknown default:
                    status = .notDetermined
                }
                completion(status)
            }
        }
    }

    func requestPermission(completion: @escaping (Bool, NotificationPermissionStatus) -> Void) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Notification permission error: \(error.localizedDescription)")
                    }
                    
                    self.getPermissionStatus { status in
                        print(granted ? "Permission granted" : "Permission denied")
                        completion(granted, status)
                    }
                }
            }
    }

    func openAppSettings() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(settingsUrl) else {
            print("⚠️ Cannot open Settings URL")
            return
        }
        UIApplication.shared.open(settingsUrl)
    }
    
    func scheduleNotification(
        identifier: String,
        title: String,
        subtitle: String? = nil,
        body: String,
        dateComponents: DateComponents,
        repeats: Bool = true,
        completion: ((Error?) -> Void)? = nil
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        if let subtitle = subtitle {
            content.subtitle = subtitle
        }
        content.body = body
        content.sound = .default
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: repeats)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error scheduling notification '\(identifier)': \(error)")
                } else {
                    print("Notification '\(identifier)' scheduled")
                }
                completion?(error)
            }
        }
    }
    
    func cancelNotifications(withIdentifiers identifiers: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        print("🔕 Cancelled notifications: \(identifiers.joined(separator: ", "))")
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🔕 All notifications cancelled")
    }
    
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
}

struct NotificationPermissionAlert: ViewModifier {
    @Binding var isPresented: Bool
    var onOpenSettings: (() -> Void)?
    
    func body(content: Content) -> some View {
        content
            .alert("Notifications Disabled", isPresented: $isPresented) {
                Button("Cancel", role: .cancel) { }
                Button("Open Settings") {
                    NotificationHelper.shared.openAppSettings()
                    onOpenSettings?()
                }
            } message: {
                Text("Notifications are disabled for this app. Please enable them in Settings to receive reminders.")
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
