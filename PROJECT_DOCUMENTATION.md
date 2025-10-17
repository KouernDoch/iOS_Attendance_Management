# 📱 Attendance Management iOS App - Project Documentation

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture & Design Patterns](#architecture--design-patterns)
3. [Features & Modules](#features--modules)
4. [Technical Stack](#technical-stack)
5. [Project Structure](#project-structure)
6. [Authentication System](#authentication-system)
7. [Data Models](#data-models)
8. [Network Layer](#network-layer)
9. [UI Components](#ui-components)
10. [Localization](#localization)
11. [Validation System](#validation-system)
12. [User Roles & Permissions](#user-roles--permissions)
13. [API Integration](#api-integration)
14. [Development Guidelines](#development-guidelines)
15. [Setup & Installation](#setup--installation)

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

### **Frontend**

- **SwiftUI** - Modern declarative UI framework
- **Combine** - Reactive programming for data binding
- **Core Data** - Local data persistence (if needed)

### **Backend Integration**

- **RESTful API** communication
- **JWT Authentication** with refresh token support
- **Keychain Services** for secure token storage

### **Additional Frameworks**

- **LocalAuthentication** - Biometric authentication
- **UserNotifications** - Push and local notifications
- **Foundation** - Core iOS functionality

---

## 📁 Project Structure

```
RDA/
├── App/                          # App entry point and configuration
│   ├── RDA.swift                 # Main app structure
│   └── AppDelegate.swift         # App lifecycle management
├── Models/                       # Data models
│   ├── Authentication/           # Auth-related models
│   ├── Policy/                   # Policy and rules models
│   └── UIModel/                  # UI-specific models
├── Views/                        # SwiftUI views
│   ├── ContentView.swift         # Main content view
│   └── Features/                 # Feature-specific views
│       ├── Authentication/       # Login/Logout views
│       ├── Attendance/           # Attendance management
│       ├── Dashboard/            # Dashboard views
│       ├── Profile/              # User profile
│       ├── Request/              # Request management
│       └── Schedule/             # Schedule views
├── ViewModels/                   # MVVM ViewModels
│   ├── Authentication/           # Auth ViewModels
│   ├── Attendance/               # Attendance ViewModels
│   └── Policy/                   # Policy ViewModels
├── Networks/                     # Network layer
│   ├── APIEndpoints.swift        # API endpoint definitions
│   ├── NetworkManager.swift      # Network request handling
│   ├── NetworkError.swift        # Error handling
│   └── Services/                 # Service implementations
├── Shared/                       # Shared components
│   ├── Helper/                   # Utility helpers
│   ├── Utils/                    # Utility functions
│   └── View/                     # Reusable UI components
├── Resources/                    # App resources
│   ├── Assets/                   # Images, colors, fonts
│   └── Localization/             # Multi-language support
└── Utils/                        # Additional utilities
```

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
struct Auth {
    let message: String
    let status: String
    let requestedTime: String
    let payload: Payload
}

struct CurrentUser {
    let userID: String
    let fullName: String
    let email: String
    let userInfo: UserInfo
    let createdAt: String
    let updatedAt: String
}
```

### **Attendance Models**

```swift
struct AttendanceRecord {
    let id = UUID()
    let date: Date
    let checkInTime: String
    let checkOutTime: String?
    let status: AttendanceStatus
    let isPermissionApproved: Bool
}

enum AttendanceStatus {
    case checkIn, lateCheckIn, checkOut, earlyCheckOut
    case permission, missCheckIn, missCheckOut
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

## 🚀 Setup & Installation

### **Prerequisites**

- **Xcode 15.0+**
- **iOS 16.0+**
- **Swift 5.9+**

### **Installation Steps**

1. **Clone Repository**

   ```bash
   git clone [repository-url]
   cd Attendance_Management-iOS
   ```

2. **Open Project**

   ```bash
   open RDA.xcodeproj
   ```

3. **Configure API Endpoints**

   - Update `APIEndpoints.swift` with your backend URL
   - Configure authentication endpoints

4. **Build and Run**
   - Select target device/simulator
   - Build and run the project

### **Configuration**

- **API Base URL**: Update in `APIEndpoints.swift`
- **App Bundle ID**: Configure in project settings
- **Push Notifications**: Configure in `AppDelegate.swift`
- **Biometric Authentication**: Enable in project capabilities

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

## 📞 Support & Contact

For technical support or questions about this project, please contact the development team or refer to the project repository documentation.

---

**Document Version**: 1.0  
**Last Updated**: January 2025  
**Project Status**: Active Development

---

_This documentation provides a comprehensive overview of the Attendance Management iOS App. For detailed implementation specifics, please refer to the source code and inline documentation._
