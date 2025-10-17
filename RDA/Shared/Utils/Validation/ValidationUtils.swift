import Foundation

enum ValidationResult {
    case valid
    case invalid(String)
    
    var isValid: Bool {
        switch self {
        case .valid:
            return true
        case .invalid:
            return false
        }
    }
    
    var errorMessage: String? {
        switch self {
        case .valid:
            return nil
        case .invalid(let message):
            return message
        }
    }
}




// set rules
struct ValidationRules {
    static let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    static let passwordMinLength = 6
    static let passwordMaxLength = 50
}



// validation class
class ValidationUtils {
    
    static func validateEmail(_ email: String) -> ValidationResult {
        // Check email empty
        if email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .invalid("Email is required")
        }
        
        // Check email format
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", ValidationRules.emailRegex)
        if !emailPredicate.evaluate(with: email) {
            return .invalid("Please enter a valid email address")
        }
        
        // email length
        if email.count > 100 {
            return .invalid("Email is too long (maximum 100 characters)")
        }
        
        return .valid
    }
    
    static func validatePassword(_ password: String) -> ValidationResult {
        // Check if empty
        if password.isEmpty {
            return .invalid("Password is required")
        }
        
        // Check minimum length
        if password.count < ValidationRules.passwordMinLength {
            return .invalid("Password must be at least \(ValidationRules.passwordMinLength) characters long")
        }
        
        // Check maximum length
        if password.count > ValidationRules.passwordMaxLength {
            return .invalid("Password must be no more than \(ValidationRules.passwordMaxLength) characters long")
        }
        
        // Check for at least one letter and one number
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        
        if !hasLetter {
            return .invalid("Password must contain at least one letter")
        }
        
        if !hasNumber {
            return .invalid("Password must contain at least one number")
        }
        
        return .valid
    }
    
    static func validateLoginForm(email: String, password: String) -> (email: ValidationResult, password: ValidationResult) {
        return (
            email: validateEmail(email),
            password: validatePassword(password)
        )
    }
    
    // - Real-time Validation for live feedback
    static func validateEmailLive(_ email: String) -> ValidationResult {
        if email.isEmpty {
            return .valid // not shown when empty
        }
        
        if email.count < 3 {
            return .valid // if less then 3 not show
        }
        
        return validateEmail(email)
    }
    
    static func validatePasswordLive(_ password: String) -> ValidationResult {
        if password.isEmpty {
            return .valid
        }
        
        if password.count < ValidationRules.passwordMinLength {
            return .invalid("Password must be at least \(ValidationRules.passwordMinLength) characters long")
        }
        
        return .valid
    }
}


// Validation case
enum ValidationError: String, CaseIterable {
    case emailRequired = "Email is required"
    case emailInvalid = "Please enter a valid email address"
    case emailTooLong = "Email is too long (maximum 100 characters)"
    case passwordRequired = "Password is required"
    case passwordTooShort = "Password must be at least 6 characters long"
    case passwordTooLong = "Password must be no more than 50 characters long"
    case passwordNoLetter = "Password must contain at least one letter"
    case passwordNoNumber = "Password must contain at least one number"
    
    var localizedMessage: String {
        return self.rawValue
    }
}
