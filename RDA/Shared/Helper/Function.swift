import SwiftUI
func getLanguageName(identifier: String)-> String{
    switch identifier{
    case "en": return "English"
    case "km": return "Khmer"
    case "ko": return "Korean"
    default: return "English"
    }
}
