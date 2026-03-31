# RDA — Attendance Management (iOS)

**Product type:** Native iOS application (Swift / SwiftUI) for attendance, schedules, requests, notifications, and role-based administration in an educational organization context.

**Repository / target:** Xcode project `RDA.xcodeproj`, main app sources under `RDA/`.

**Document version:** 1.0 (March 2026)

---

## 1. Purpose and scope

The app allows **Admin**, **Staff**, and **Student** users to:

- Sign in and maintain a session with the backend API.
- View dashboards tailored to role.
- Record and review **attendance** (role-specific flows).
- Create and track **requests** (e.g. leave, permission, overtime) with admin/staff handling where applicable.
- View **schedules** (admin-focused implementation is present in the codebase).
- Manage **profile** settings (language, theme, policies, and admin rule/configuration screens where applicable).
- Receive **push notifications** via Firebase Cloud Messaging (FCM), integrated with Apple Push Notification service (APNs).

This document describes the **technical shape** of the project as reflected in source. For a longer narrative README with feature lists, see `README.md` (note: some README sections may use placeholders; prefer this file and the code for factual accuracy).

---

## 2. Technology stack

| Area | Choice |
|------|--------|
| UI | SwiftUI |
| Concurrency | `async` / `await`, `Task` |
| Networking | `URLSession` via `NetworkManager` |
| Serialization | `Codable` |
| Secure storage | Keychain (`SwiftKeychainWrapper`) for tokens, device id, FCM token |
| Push / analytics | Firebase (Messaging, Analytics, Core) — see `AppDelegate`, `GoogleService-Info.plist` |
| Excel (where used) | CoreXLSX (Swift Package Manager) |
| Localization | `Localizable.strings` under `RDA/Resources/Localization/` (e.g. English, Khmer, Korean) |

---

## 3. Architecture

### 3.1 High-level pattern

- **Feature-first layout** under `RDA/Features/`: each major domain (Authentication, Attendance, Dashbord, Notification, Profile, Request, Schedule) is split by **role** where needed (Admin / Staff / Student).
- **MVVM-style separation:** Views in `View/`, logic in `ViewModel/`, DTOs in `Model/` within each feature.
- **Shared UI and utilities** under `RDA/Shared/` (views, helpers, extensions, auth utilities).

### 3.2 App entry

- `RDA/App/RDA.swift` — SwiftUI app lifecycle, root UI (e.g. session gate with `Authentication`).
- `RDA/App/AppDelegate.swift` — notifications, Firebase, APNs registration callback, delegates FCM/APNs token handling into shared auth layer where appropriate.
- `RDA/App/ContentView.swift` — main tab / navigation composition.

### 3.3 Networking

- `RDA/Networks/NetworkManager.swift` — HTTP methods, optional `Authorization: Bearer` header, connectivity checks, decoding errors.
- `RDA/Networks/Endpoint/APIEndpoints.swift` — central definition of REST paths (auth, attendance, export, schedule, etc.).
- `RDA/Networks/Services/` — service protocol/implementation pairs (e.g. `UserService`).

**Configuration note:** `APIEndpoints` defines a **default `baseURL`** and an alternate **`privateUrl`** for local/private networks. Update these for your environment before production; do not commit secrets.

---

## 4. Authentication and session

### 4.1 Components

- `RDA/Shared/Utils/Auth/Authentication.swift` — session state (`loggedIn`), Keychain read/write for credentials, optional **access-token refresh** scheduling, and **device identifier** handling for login reliability.
- `RDA/Networks/Services/Implementations/UserService.swift` — login, refresh token, logout, profile/PIN helpers, FCM token refresh used around login.

### 4.2 Stored credentials (Keychain)

Typical keys (see `Authentication.KeychainKey`):

- Access and refresh tokens  
- Role  
- Device ID (used as `deviceId` in login payload)  
- FCM token  

UserDefaults may store **token expiry** metadata used by refresh logic (see `Authentication` implementation).

### 4.3 Login flow and device ID (important)

The backend login request includes **`deviceId`** and **`fcmToken`**. On iOS, a reliable device id is derived from the **APNs device token** once `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` runs.

Current design intent:

1. **`UserService.login`** triggers **remote notification registration** and **waits** (with timeout) for the APNs callback to persist the hex token as `deviceId` via `Authentication.persistAPNsDeviceToken(_:)`.
2. **`AppDelegate`** implements the system delegate method and calls the same `persistAPNsDeviceToken` path so there is a **single place** that writes `deviceId` to Keychain.
3. If APNs does not deliver within the timeout (e.g. simulator, permissions, network), **`ensureDeviceID()`** generates a **stable UUID**, stores it in Keychain, and login proceeds so `deviceId` is never empty when calling the login API.

FCM token refresh (`refreshFCMTokenV2`) is used so the login payload carries a current push token when possible.

### 4.4 Authenticated API calls

`NetworkManager` can attach the bearer token from `Authentication.shared.getAccessToken()` when `requiresAuth` is true.

---

## 5. Major functional modules (code map)

| Module | Location (typical) |
|--------|---------------------|
| Login, welcome, PIN flows | `RDA/Features/Authentication/` |
| Dashboards | `RDA/Features/Dashbord/{Admin,Staff,Student}/` |
| Attendance | `RDA/Features/Attendance/` |
| Requests | `RDA/Features/Request/` |
| Schedule | `RDA/Features/Schedule/` |
| Notifications | `RDA/Features/Notification/` |
| Profile & admin rules/config | `RDA/Features/Profile/` |

---

## 6. Building and running

1. **Requirements:** macOS with Xcode (project targets iOS per `RDA-Info.plist` / project settings; README cites iOS 16+ as a baseline — confirm in Xcode).
2. Open **`RDA.xcodeproj`**.
3. Select a development team and bundle identifier in **Signing & Capabilities**.
4. Ensure **Push Notifications** and related capabilities match your provisioning profile if testing real pushes.
5. Place a valid **`GoogleService-Info.plist`** under the app target if using Firebase (file is present in `RDA/` in this repo; replace with your own for production).
6. Adjust **`APIEndpoints.baseURL`** / `privateUrl` for your backend.
7. Build and run (⌘R).

---

## 7. Testing

- Unit test target references exist under the project (e.g. `RDA AppTests`).
- UI test target references exist (e.g. `RDA AppUITests`).

Run tests from Xcode’s Test navigator or `xcodebuild test` with the appropriate scheme.

---

## 8. Security and operational notes

- **HTTPS:** `APIEndpoints` may use `http://` for development IPs. Production should use **TLS** and pinned expectations per your security policy.
- **Tokens:** Treat access/refresh tokens as sensitive; they live in Keychain, not in source.
- **Logs:** Debug-only logging may be used in networking/auth; avoid logging full tokens in release builds.
- **Device ID semantics:** Hex string from APNs vs UUID fallback implies the backend should treat `deviceId` as an **opaque client identifier**, not a guaranteed hardware ID.

---

## 9. Maintenance checklist for new contributors

- Add API routes in **`APIEndpoints`** and matching **service** methods; keep request/response types **`Codable`** and aligned with server contracts.
- For new screens, follow existing **feature folder** + **MVVM** layout.
- After changing auth, verify **login**, **refresh**, **logout**, and **push registration** on a physical device.
- Update this document when you change global behaviors (auth, base URL, push strategy).

---

*End of project documentation.*
