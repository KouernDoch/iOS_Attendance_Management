//
//  DateView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct DateView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    let label: String
    let selectedDate: String
    var iconUrl: String = "calendar"
    
    private var formattedDate: String {
        let possibleFormats = [
            "HH:mm:ss",
            "yyyy-MM-dd",
            "dd MMMM yyyy", 
            "dd MMM yyyy"   
        ]
        
        let outputFormatForTime = "HH:mm"
        let outputFormatForDate = "dd MMM yyyy"
        let locale = Locale(identifier: "en_US_POSIX")
        
        for format in possibleFormats {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = format
            inputFormatter.locale = locale
            
            if let parsedDate = inputFormatter.date(from: selectedDate) {
                let outputFormatter = DateFormatter()
                outputFormatter.locale = locale
                
                // If format includes time, use time output; otherwise, use date output
                if format.contains("H") {
                    outputFormatter.dateFormat = outputFormatForTime
                } else {
                    outputFormatter.dateFormat = outputFormatForDate
                }
                
                return outputFormatter.string(from: parsedDate)
            }
        }
        
        // fallback if nothing matched
        return selectedDate
    }

    
    var body: some View {
        VStack(alignment: .leading, spacing: 10){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 15){
                    if(colorScheme == .dark){
                        Image(systemName: iconUrl)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundStyle(.white)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(languageManager.localizedString(forKey: formattedDate))
                                .foregroundStyle(.white)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                        }
                    }else {
                        Image(systemName: iconUrl)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundStyle(.prime)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(languageManager.localizedString(forKey: formattedDate))
                                .foregroundStyle(.gra)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                        }
                    }
                }
                .frame(maxWidth: .infinity,alignment: .leading)
                .padding()
                .background(
                    (colorScheme == .light ? Color.gray.opacity(0.13) : Color.white.opacity(0.05))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            (colorScheme == .light ? Color.clear : Color.gray.opacity(0.6)),
                            lineWidth: 1
                        )
                }
                .cornerRadius(10)
            }
        }
    }
}


#Preview {
    DateView(label: "Start Date", selectedDate: "15:00:00")
        .environmentObject(LanguageManager())
}

