import SwiftUI
import UIKit
extension String {
    func capitalizingFirstLetter() -> String {
        return prefix(1).capitalized + dropFirst()
    }

    mutating func capitalizeFirstLetter() {
        self = self.capitalizingFirstLetter()
    }
    
    
    func formattedDate() -> String {
        let possibleFormats = [
            "yyyy-MM-dd",   // e.g. "2020-11-20"
            "dd MMMM yyyy", // e.g. "10 November 2025"
            "dd MMM yyyy"   // e.g. "10 Nov 2025"
        ]
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd MMM yyyy" // → "10 Nov 2025"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        for format in possibleFormats {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = format
            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            if let dateObject = inputFormatter.date(from: self) {
                return outputFormatter.string(from: dateObject)
            }
        }
        
        // fallback if none match
        return self
    }
    
    func formattedTime() -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let date = inputFormatter.date(from: self) else {
            return self // fallback if parsing fails
        }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "HH:mm"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        return outputFormatter.string(from: date)
    }

}


extension View{
    func disableWithOpacity(_ condtion: Bool)-> some View{
        self
            .disabled(condtion)
            .opacity(condtion ? 0.6 : 1)
    }
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
extension Binding where Value == String{
    func limit(_ length: Int)-> Self{
        if self.wrappedValue.count > length{
            DispatchQueue.main.async {
                self.wrappedValue = String(self.wrappedValue.prefix(length))
            }
        }
        return self
    }
}

extension Date {
    
    func toRequestDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: self)
    }
    
    func toRequestTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: self)
    }

}

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
