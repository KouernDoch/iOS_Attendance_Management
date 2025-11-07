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
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = timeFormatter.date(from: selectedDate) {
            let timeOutputFormatter = DateFormatter()
            timeOutputFormatter.dateFormat = "HH:mm"
            return timeOutputFormatter.string(from: date)
        }
        
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: selectedDate) {
            let dateOutputFormatter = DateFormatter()
            dateOutputFormatter.dateFormat = "dd MMM yyyy" // "07 Nov 2025"
            return dateOutputFormatter.string(from: date)
        }
        
        
        return selectedDate
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 12){
                    Image(systemName: iconUrl)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                        .foregroundStyle(.prime)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(languageManager.localizedString(forKey: formattedDate))
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    }
                }
                .frame(maxWidth: .infinity,alignment: .leading)
                .padding()
                .background(.thinMaterial)
                .cornerRadius(15)
            }
        }
    }
}


#Preview {
    DateView(label: "Start Date", selectedDate: "15:00:00")
        .environmentObject(LanguageManager())
}

