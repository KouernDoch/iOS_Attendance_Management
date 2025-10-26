# 📱 Attendance Management iOS App

[![iOS](https://img.shields.io/badge/iOS-16.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)](https://swift.org/)
[![Xcode](https://img.shields.io/badge/Xcode-15.0+-blue.svg)](https://developer.apple.com/xcode/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A comprehensive iOS application for educational institutions to manage student and staff attendance with role-based access control, real-time tracking, and multi-language support.

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/your-username/Attendance_Management-iOS.git
cd Attendance_Management-iOS

# Open in Xcode
open RDA.xcodeproj

# Build and run
# Select your target device and press Cmd+R
```

## 📋 Table of Contents

1. [Project Overview](#-project-overview)
2. [Features](#-features)
3. [Quick Start](#-quick-start)
4. [Architecture](#️-architecture--design-patterns)
5. [Technical Stack](#-technical-stack)
6. [Project Structure](#-project-structure)
7. [Authentication System](#-authentication-system)
8. [Data Models](#-data-models)
9. [Network Layer](#-network-layer)
10. [UI Components](#-ui-components)
11. [Localization](#-localization)
12. [Validation System](#-validation-system)
13. [User Roles & Permissions](#-user-roles--permissions)
14. [API Integration](#-api-integration)
15. [Development Guidelines](#️-development-guidelines)
16. [Setup & Installation](#-setup--installation)
17. [Screenshots](#-screenshots)
18. [Contributing](#-contributing)
19. [Support](#-support--contact)

---

## 🎯 Project Overview

**Attendance Management iOS App** is a comprehensive mobile application designed for educational institutions to manage student and staff attendance. The app supports multiple user roles (Admin, Student, Staff) with role-based access control and provides real-time attendance tracking, reporting, and management features.

### Key Objectives

- Digital transformation of attendance tracking
- Real-time attendance monitoring
- Role-based access control
- Multi-language support
- Offline capability with mock data fallback
- Secure authentication with biometric support

---

## 🏗️ Architecture & Design Patterns

### Architecture Pattern

- **MVVM (Model-View-ViewModel)** - Clean separation of concerns
- **Repository Pattern** - Centralized data management
- **Dependency Injection** - Loose coupling between components

### Design Patterns Used

- **Observer Pattern** - `@Published` properties for reactive UI updates
- **Singleton Pattern** - NetworkManager, Authentication, LanguageManager
- **Factory Pattern** - View creation based on user roles
- **Strategy Pattern** - Different validation strategies for different fields

---

## 🚀 Features & Modules

### 1. **Authentication Module**

- **Login System** with email/password validation
- **Biometric Authentication** (Face ID/Touch ID)
- **JWT Token Management** with Keychain storage
- **Mock Data Fallback** for offline testing
- **Real-time Form Validation**

### 2. **Dashboard Module**

- **Admin Dashboard**: Overview of all students' attendance
- **Student Dashboard**: Personal attendance tracking
- **Staff Dashboard**: Class-specific attendance management
- **Real-time Statistics** with visual charts
- **Attendance Summary** with color-coded status

### 3. **Attendance Management**

- **Check-in/Check-out** functionality
- **Swipe-to-Action** interface
- **Time-based Validation** (8:00 AM check-in deadline)
- **Status Tracking**: On-time, Late, Early, Missed, Permission
- **Monthly Filtering** and search capabilities
- **Attendance History** with detailed records

### 4. **Request Management**

- **Permission Requests** for absences
- **Overtime Requests** for extended study
- **Leave Applications** with reason tracking
- **Approval Workflow** for admin review

### 5. **Schedule Management**

- **Class Schedules** display
- **Time Table** management
- **Shift Information** tracking

### 6. **Profile Management**

- **User Information** display
- **Language Selection** (English, Khmer, Korean)
- **Theme Selection** (Light/Dark/System)
- **Settings Configuration**
- **Password Management**

### 7. **Notification System**

- **Push Notifications** for attendance reminders
- **Local Notifications** for check-in/out alerts
- **Permission Request** notifications

---

## 💻 Technical Stack

### **Core Technologies**

| Technology  | Version | Purpose                               |
| ----------- | ------- | ------------------------------------- |
| **SwiftUI** | 5.0+    | Modern declarative UI framework       |
| **Combine** | 5.0+    | Reactive programming for data binding |
| **Swift**   | 5.9+    | Primary programming language          |
| **iOS**     | 16.0+   | Target platform version               |

### **Architecture & Patterns**

- **MVVM (Model-View-ViewModel)** - Clean separation of concerns
- **Repository Pattern** - Centralized data management
- **Dependency Injection** - Loose coupling between components
- **Observer Pattern** - `@Published` properties for reactive UI updates
- **Singleton Pattern** - NetworkManager, Authentication, LanguageManager

### **Networking & Data**

- **URLSession** - Native networking with async/await
- **JWT Authentication** - Secure token-based authentication
- **Keychain Services** - Secure credential storage
- **JSON Codable** - Type-safe JSON parsing
- **Core Data** - Local data persistence (optional)

### **Security & Authentication**

- **LocalAuthentication** - Biometric authentication (Face ID/Touch ID)
- **Keychain Services** - Secure token and credential storage
- **Certificate Pinning** - Enhanced network security
- **Input Validation** - Comprehensive form validation

### **User Experience**

- **UserNotifications** - Push and local notifications
- **Core Location** - Location-based features (if needed)
- **AVFoundation** - Camera and media capabilities
- **StoreKit** - In-app purchases (if needed)

### **Development Tools**

- **Xcode** 15.0+ - Integrated development environment
- **Swift Package Manager** - Dependency management
- **Git** - Version control
- **CocoaPods** - Alternative dependency manager (if needed)

---

## 📁 Project Structure

```
RDA/
├── App/                          # App entry point and configuration
│   ├── RDA.swift                 # Main app structure
│   ├── AppDelegate.swift         # App lifecycle management
│   └── ContentView.swift         # Main content view
├── Features/                     # Feature-based modules
│   ├── Authentication/           # Authentication module
│   │   ├── Model/                # Auth data models
│   │   │   ├── AuthModel.swift
│   │   │   ├── ChangePasswordModel.swift
│   │   │   └── ForgotPasswordModel.swift
│   │   ├── View/                 # Auth UI views
│   │   │   ├── Login/
│   │   │   ├── ChangePassword/
│   │   │   ├── ForgotPassword/
│   │   │   ├── ResetPassword/
│   │   │   ├── VerifiyOPT/
│   │   │   ├── WelcomeScreen/
│   │   │   └── Views/
│   │   └── ViewModel/            # Auth ViewModels
│   │       ├── AuthViewModel.swift
│   │       ├── ChangePasswordViewModel.swift
│   │       └── ForgotPasswordViewModel.swift
│   ├── Attendance/               # Attendance management
│   │   ├── Admin/                # Admin attendance features
│   │   │   ├── Model/AttendanceModels.swift
│   │   │   ├── View/
│   │   │   └── ViewModel/
│   │   ├── Staff/                # Staff attendance features
│   │   │   ├── Model/
│   │   │   ├── View/
│   │   │   └── ViewModel/
│   │   ├── Student/              # Student attendance features
│   │   │   ├── Model/
│   │   │   ├── View/
│   │   │   └── ViewModel/
│   │   └── view/                 # Shared attendance views
│   │       ├── AdminView/
│   │       ├── StudentView/
│   │       └── DateSelect.swift
│   ├── Dashboard/                # Dashboard modules
│   │   ├── Admin/                # Admin dashboard
│   │   │   ├── Model/
│   │   │   ├── View/
│   │   │   └── ViewModel/
│   │   ├── Staff/                # Staff dashboard
│   │   │   ├── Helper/
│   │   │   ├── Model/
│   │   │   ├── View/
│   │   │   └── ViewModel/
│   │   └── Student/              # Student dashboard
│   │       ├── Model/
│   │       ├── View/
│   │       └── ViewModel/
│   ├── Notification/             # Notification system
│   │   ├── Admin/                # Admin notifications
│   │   ├── Staff/                # Staff notifications
│   │   ├── Student/              # Student notifications
│   │   └── Views/                # Shared notification views
│   │       ├── NotificationCard.swift
│   │       ├── NotificationTab.swift
│   │       └── notificationTabs/
│   ├── Profile/                  # User profile management
│   │   ├── Admin/                # Admin profile
│   │   ├── Staff/                # Staff profile
│   │   ├── Student/              # Student profile
│   │   └── Views/                # Shared profile views
│   │       ├── Dropdown/
│   │       ├── Language/
│   │       ├── List/
│   │       ├── Policy/
│   │       ├── ProfileInformation/
│   │       └── Section/
│   ├── Request/                  # Request management
│   │   ├── Admin/                # Admin request handling
│   │   ├── Staff/                # Staff request features
│   │   ├── Student/              # Student request submission
│   │   └── RequestView.swift     # Shared request views
│   └── Schedule/                 # Schedule management
│       ├── Admin/                # Admin schedule management
│       ├── Staff/                # Staff schedule features
│       └── Student/              # Student schedule viewing
├── Networks/                     # Network layer
│   ├── APIEndpoints.swift        # API endpoint definitions
│   ├── NetworkError.swift        # Error handling
│   ├── NetworkManager.swift      # Network request handling
│   ├── Request/                  # Request models
│   │   └── LoginRequest.swift
│   └── Services/                 # Service implementations
│       ├── Implementations/
│       │   └── UserService.swift
│       └── Protocols/
│           └── UserServiceProtocol.swift
├── Resources/                    # App resources
│   ├── Assets/                   # Images, colors, fonts
│   │   └── Assets.xcassets/
│   │       ├── AppIcon.appiconset/
│   │       ├── Background Image/
│   │       ├── Colors/
│   │       ├── Flags/
│   │       ├── Icons/
│   │       ├── Image/
│   │       └── Student/
│   ├── Fonts/                    # Custom fonts
│   │   ├── KantumruyPro-VariableFont_wght.ttf
│   │   ├── NotoSans-VariableFont_wdth,wght.ttf
│   │   └── NotoSansKR-VariableFont_wght.ttf
│   └── Localization/             # Multi-language support
│       ├── en.lproj/
│       ├── km.lproj/
│       └── ko.lproj/
├── Shared/                       # Shared components
│   ├── Extension/                # Swift extensions
│   │   └── Extension.swift
│   ├── Helper/                   # Utility helpers
│   │   ├── BiometricManager.swift
│   │   ├── Function.swift
│   │   ├── LanguageManager.swift
│   │   └── LocalNotification.swift
│   ├── Utils/                    # Utility functions
│   │   ├── Auth/
│   │   │   └── Authentication.swift
│   │   ├── Constants/
│   │   │   ├── Appearance/
│   │   │   └── Load/
│   │   ├── Custom/
│   │   │   ├── CustomButtonStyle.swift
│   │   │   └── CustomUnderline.swift
│   │   ├── UIModel/
│   │   │   └── TabModel.swift
│   │   └── Validation/
│   │       └── ValidationUtils.swift
│   └── View/                     # Reusable UI components
│       ├── BackButton/
│       ├── Button/
│       ├── CheckScreenWithRole/
│       ├── Header/
│       ├── Image/
│       ├── Picker/
│       ├── Tabbar/
│       └── TextField/
│           ├── background/
│           └── base/
├── RDA AppTests/                 # Unit tests
│   └── EasyCheck_AppTests.swift
├── RDA AppUITests/               # UI tests
│   ├── RDA_AppUITests.swift
│   └── RDA_AppUITestsLaunchTests.swift
├── RDA-Info.plist               # App configuration
└── RDA.xcodeproj/               # Xcode project files
    ├── project.pbxproj
    ├── project.xcworkspace/
    └── xcshareddata/
```

### **Architecture Benefits**

- **🎯 Feature-Based Organization**: Each feature is self-contained with its own models, views, and ViewModels
- **🔄 Role-Based Separation**: Admin, Staff, and Student features are clearly separated
- **♻️ Shared Components**: Common UI components and utilities are centralized
- **🌐 Network Layer**: Centralized API management with protocol-based services
- **🎨 Resource Management**: Organized assets, fonts, and localization files
- **🧪 Testing Structure**: Separate test targets for unit and UI testing

---

## 🔐 Authentication System

### **Authentication Flow**

1. **Login Screen** with email/password validation
2. **Biometric Authentication** (optional)
3. **JWT Token Exchange** with backend
4. **Token Storage** in Keychain
5. **Role-based Navigation** to appropriate dashboard

### **Security Features**

- **Input Validation** with real-time feedback
- **Secure Token Storage** using Keychain
- **Biometric Authentication** support
- **Session Management** with refresh tokens
- **Mock Data Fallback** for offline testing

### **Key Components**

- `AuthViewModel` - Authentication state management
- `Authentication` - Token and session management
- `BiometricManager` - Biometric authentication handling
- `ValidationUtils` - Input validation utilities

---

## 📊 Data Models

### **Authentication Models**

```swift
// MARK: - Authentication Response Model
struct Auth: Codable {
    let message: String
    let status: String
    let requestedTime: String
    let payload: Payload

    struct Payload: Codable {
        let accessToken: String
        let refreshToken: String
        let currentUser: CurrentUser

        enum CodingKeys: String, CodingKey {
            case accessToken = "access_token"
            case refreshToken = "refresh_token"
            case currentUser
        }
    }
}

// MARK: - User Information Model
struct CurrentUser: Codable, Identifiable {
    let id: String
    let fullName: String
    let email: String
    let userInfo: UserInfo
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id = "userId"
        case fullName, email, userInfo, createdAt, updatedAt
    }
}

// MARK: - User Details Model
struct UserInfo: Codable {
    let role: UserRole
    let imageURL: String?
    let university: String?

    enum CodingKeys: String, CodingKey {
        case role, university
        case imageURL = "image_url"
    }
}

enum UserRole: String, Codable, CaseIterable {
    case admin = "admin"
    case student = "student"
    case staff = "staff"
}
```

### **Attendance Models**

```swift
// MARK: - Attendance Record Model
struct AttendanceRecord: Codable, Identifiable {
    let id: UUID
    let date: Date
    let checkInTime: String
    let checkOutTime: String?
    let status: AttendanceStatus
    let isPermissionApproved: Bool
    let studentID: String
    let notes: String?

    init(date: Date, checkInTime: String, checkOutTime: String? = nil,
         status: AttendanceStatus, isPermissionApproved: Bool = false,
         studentID: String, notes: String? = nil) {
        self.id = UUID()
        self.date = date
        self.checkInTime = checkInTime
        self.checkOutTime = checkOutTime
        self.status = status
        self.isPermissionApproved = isPermissionApproved
        self.studentID = studentID
        self.notes = notes
    }
}

// MARK: - Attendance Status Enum
enum AttendanceStatus: String, Codable, CaseIterable {
    case checkIn = "check_in"
    case lateCheckIn = "late_check_in"
    case checkOut = "check_out"
    case earlyCheckOut = "early_check_out"
    case permission = "permission"
    case missCheckIn = "miss_check_in"
    case missCheckOut = "miss_check_out"

    var displayName: String {
        switch self {
        case .checkIn: return "Checked In"
        case .lateCheckIn: return "Late Check-in"
        case .checkOut: return "Checked Out"
        case .earlyCheckOut: return "Early Check-out"
        case .permission: return "Permission"
        case .missCheckIn: return "Missed Check-in"
        case .missCheckOut: return "Missed Check-out"
        }
    }

    var color: Color {
        switch self {
        case .checkIn, .checkOut: return .green
        case .lateCheckIn, .earlyCheckOut: return .orange
        case .permission: return .blue
        case .missCheckIn, .missCheckOut: return .red
        }
    }
}
```

### **Request Models**

```swift
// MARK: - Permission Request Model
struct PermissionRequest: Codable, Identifiable {
    let id: UUID
    let studentID: String
    let requestType: RequestType
    let reason: String
    let startDate: Date
    let endDate: Date
    let status: RequestStatus
    let submittedAt: Date
    let reviewedAt: Date?
    let reviewedBy: String?
    let adminNotes: String?

    enum RequestType: String, Codable, CaseIterable {
        case absence = "absence"
        case lateArrival = "late_arrival"
        case earlyDeparture = "early_departure"
        case overtime = "overtime"
    }

    enum RequestStatus: String, Codable, CaseIterable {
        case pending = "pending"
        case approved = "approved"
        case rejected = "rejected"

        var displayName: String {
            switch self {
            case .pending: return "Pending Review"
            case .approved: return "Approved"
            case .rejected: return "Rejected"
            }
        }
    }
}
```

---

## 🌐 Network Layer

### **API Endpoints**

- **Base URL**: `http://96.9.81.187:8080/api/v1`
- **Login**: `POST /auths/login`
- **Authentication**: JWT Bearer token

### **Network Features**

- **Async/Await** for modern concurrency
- **Error Handling** with custom NetworkError enum
- **Token Management** with automatic header injection
- **Mock Data Fallback** for offline development

### **Key Components**

- `NetworkManager` - Centralized network handling
- `UserService` - User-related API calls
- `APIEndpoints` - Endpoint definitions
- `NetworkError` - Error handling

---

## 🎨 UI Components

### **Reusable Components**

- **TextFieldEmail** - Email input with validation
- **TextFieldSecure** - Password input with show/hide
- **TextFieldBase** - Generic text input
- **CustomTabBar** - Bottom navigation
- **HeaderComponentView** - Page headers
- **CardAttendance** - Attendance record display

### **Custom Styling**

- **CustomButtonStyle** - Consistent button styling
- **Color Scheme** - Light/Dark theme support
- **Font Management** - Multi-language font support
- **Responsive Design** - Adaptive layouts

---

## 🌍 Localization

### **Supported Languages**

- **English** (en.lproj)
- **Khmer** (km.lproj)
- **Korean** (ko.lproj)

### **Localization Features**

- **Dynamic Language Switching** at runtime
- **Font Support** for different languages
- **RTL Support** (if needed)
- **Cultural Adaptation** for different regions

### **Key Components**

- `LanguageManager` - Language management
- `Localizable.strings` - Translation files
- `LanguagePicker` - Language selection UI

---

## ✅ Validation System

### **Email Validation**

- Required field check
- Valid email format validation
- Length limits (max 100 characters)
- Real-time feedback

### **Password Validation**

- Required field check
- Minimum length (6 characters)
- Maximum length (50 characters)
- Must contain letters and numbers
- Real-time feedback

### **Form Validation**

- Real-time validation with debouncing
- Visual feedback (red borders for invalid fields)
- Disabled submit button when form is invalid
- Clear error messages with icons

---

## 👥 User Roles & Permissions

### **Admin Role**

- **Full Dashboard Access** - Overview of all students
- **Attendance Management** - View and manage all records
- **Request Approval** - Approve/reject requests
- **Schedule Management** - Manage class schedules
- **Staff Management** - Manage staff attendance

### **Student Role**

- **Personal Dashboard** - Individual attendance tracking
- **Check-in/Check-out** - Mark attendance
- **Request Submission** - Submit permission requests
- **History View** - View personal attendance history

### **Staff Role**

- **Class Management** - Manage assigned classes
- **Student Attendance** - Track student attendance
- **Request Review** - Review student requests

---

## 🔌 API Integration

### **Authentication API**

```swift
POST /api/v1/auths/login
{
    "email": "user@example.com",
    "password": "password123"
}
```

### **Response Format**

```swift
{
    "message": "Login successful",
    "status": "OK",
    "requestedTime": "2025-01-15 10:30:00",
    "payload": {
        "access_token": "jwt_token_here",
        "refresh_token": "refresh_token_here",
        "currentUser": {
            "userId": "user_id",
            "fullName": "User Name",
            "email": "user@example.com",
            "userInfo": {
                "role": "admin",
                "image_url": "profile_image_url",
                "university": "University Name"
            }
        }
    }
}
```

---

## 🛠️ Development Guidelines

### **Code Standards**

- **SwiftUI Best Practices** - Use proper state management
- **MVVM Pattern** - Separate business logic from UI
- **Error Handling** - Comprehensive error handling
- **Documentation** - Well-documented code
- **Testing** - Unit tests for ViewModels

### **UI/UX Guidelines**

- **Consistent Design** - Follow design system
- **Accessibility** - Support VoiceOver and accessibility features
- **Responsive Design** - Support different screen sizes
- **Performance** - Optimize for smooth scrolling and animations

### **Security Guidelines**

- **Input Validation** - Validate all user inputs
- **Secure Storage** - Use Keychain for sensitive data
- **Network Security** - Use HTTPS and proper authentication
- **Data Privacy** - Follow privacy best practices

---

## 📸 Screenshots

> **Note**: Screenshots will be added here to showcase the app's key features and user interface.

### **Authentication Flow**

- Login screen with biometric authentication
- Multi-language support interface
- Theme selection (Light/Dark mode)

### **Dashboard Views**

- Admin dashboard with attendance overview
- Student personal attendance tracking
- Staff class management interface

### **Attendance Management**

- Check-in/Check-out interface
- Attendance history with status indicators
- Monthly filtering and search capabilities

### **Request Management**

- Permission request submission
- Approval workflow interface
- Request status tracking

---

## 🚀 Setup & Installation

### **Prerequisites**

| Requirement | Version | Download                                                  |
| ----------- | ------- | --------------------------------------------------------- |
| **Xcode**   | 15.0+   | [App Store](https://apps.apple.com/app/xcode/id497799835) |
| **iOS**     | 16.0+   | Device or Simulator                                       |
| **Swift**   | 5.9+    | Included with Xcode                                       |
| **macOS**   | 14.0+   | Required for development                                  |

### **Installation Steps**

#### **1. Clone the Repository**

```bash
# Clone the repository
git clone https://github.com/your-username/Attendance_Management-iOS.git
cd Attendance_Management-iOS
```

#### **2. Open in Xcode**

```bash
# Open the project in Xcode
open RDA.xcodeproj
```

#### **3. Configure Project Settings**

1. **Select your development team** in project settings
2. **Update Bundle Identifier** if needed
3. **Configure signing & capabilities**

#### **4. Configure API Endpoints**

Update the API configuration in `Networks/APIEndpoints.swift`:

```swift
struct APIEndpoints {
    static let baseURL = "http://96.9.81.187:8080/api/v1"
    // Update with your backend URL
}
```

#### **5. Build and Run**

1. **Select target device** (iPhone/iPad or Simulator)
2. **Press Cmd+R** or click the Run button
3. **Wait for build completion**

### **Configuration Options**

#### **API Configuration**

- **Base URL**: Update in `APIEndpoints.swift`
- **Authentication**: Configure JWT token handling
- **Mock Data**: Enable for offline development

#### **App Capabilities**

- **Push Notifications**: Configure in project settings
- **Biometric Authentication**: Enable Face ID/Touch ID
- **Keychain Access**: Configure for secure storage

#### **Localization**

- **Supported Languages**: English, Khmer, Korean
- **Font Support**: Configure custom fonts if needed
- **RTL Support**: Enable for right-to-left languages

### **Troubleshooting**

#### **Common Issues**

| Issue                | Solution                                     |
| -------------------- | -------------------------------------------- |
| **Build Errors**     | Clean build folder (Cmd+Shift+K) and rebuild |
| **Signing Issues**   | Check development team and bundle ID         |
| **API Connection**   | Verify network configuration and endpoints   |
| **Simulator Issues** | Reset simulator or try different device      |

#### **Development Tips**

- **Use iOS Simulator** for faster development
- **Enable Debug Logging** for API calls
- **Test on Physical Device** for biometric features
- **Use Xcode Organizer** for crash analysis

---

## 📱 App Features Summary

### **Core Features**

✅ **Multi-role Authentication** (Admin, Student, Staff)  
✅ **Real-time Attendance Tracking**  
✅ **Biometric Authentication Support**  
✅ **Multi-language Support** (English, Khmer, Korean)  
✅ **Dark/Light Theme Support**  
✅ **Offline Mode with Mock Data**  
✅ **Comprehensive Validation System**  
✅ **Role-based Dashboard Access**  
✅ **Request Management System**  
✅ **Schedule Management**  
✅ **Push Notifications**  
✅ **Responsive UI Design**

### **Technical Features**

✅ **MVVM Architecture**  
✅ **Combine Framework Integration**  
✅ **JWT Token Management**  
✅ **Keychain Security**  
✅ **Async/Await Concurrency**  
✅ **Comprehensive Error Handling**  
✅ **Real-time Form Validation**  
✅ **Modular Code Structure**

---

## 🤝 Contributing

We welcome contributions to improve the Attendance Management iOS App! Please follow these guidelines:

### **Getting Started**

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/your-username/Attendance_Management-iOS.git
   cd Attendance_Management-iOS
   ```
3. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

### **Development Workflow**

#### **Code Standards**

- Follow **Swift Style Guide** conventions
- Use **SwiftUI best practices** for UI components
- Implement **MVVM pattern** for new features
- Add **comprehensive documentation** for public APIs

#### **Commit Guidelines**

```bash
# Use conventional commit messages
git commit -m "feat: add biometric authentication support"
git commit -m "fix: resolve attendance status validation issue"
git commit -m "docs: update API integration documentation"
```

#### **Pull Request Process**

1. **Test your changes** thoroughly
2. **Update documentation** if needed
3. **Create a descriptive PR** with:
   - Clear title and description
   - Screenshots (if UI changes)
   - Testing instructions
   - Related issues (if any)

### **Development Guidelines**

#### **Code Quality**

- **Write unit tests** for ViewModels and business logic
- **Use meaningful variable names** and add comments
- **Follow SOLID principles** for maintainable code
- **Handle errors gracefully** with proper user feedback

#### **UI/UX Standards**

- **Follow iOS Human Interface Guidelines**
- **Ensure accessibility** with VoiceOver support
- **Test on multiple device sizes** (iPhone/iPad)
- **Support both Light and Dark modes**

#### **Security Considerations**

- **Validate all user inputs** before processing
- **Use secure storage** (Keychain) for sensitive data
- **Implement proper authentication** flows
- **Follow OWASP mobile security guidelines**

### **Issue Reporting**

When reporting issues, please include:

- **iOS version** and device model
- **Steps to reproduce** the issue
- **Expected vs actual behavior**
- **Screenshots or crash logs** (if applicable)

---

## 📞 Support & Contact

### **Getting Help**

- **📖 Documentation**: Check this README and inline code comments
- **🐛 Bug Reports**: Create an issue on GitHub
- **💡 Feature Requests**: Submit a feature request issue
- **💬 Discussions**: Use GitHub Discussions for questions

### **Contact Information**

- **GitHub Repository**: [Attendance_Management-iOS](https://github.com/your-username/Attendance_Management-iOS)
- **Issues**: [GitHub Issues](https://github.com/your-username/Attendance_Management-iOS/issues)
- **Discussions**: [GitHub Discussions](https://github.com/your-username/Attendance_Management-iOS/discussions)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

**Document Version**: 2.0  
**Last Updated**: January 2025  
**Project Status**: Active Development  
**Maintainer**: Development Team

---

_This documentation provides a comprehensive overview of the Attendance Management iOS App. For detailed implementation specifics, please refer to the source code and inline documentation._
