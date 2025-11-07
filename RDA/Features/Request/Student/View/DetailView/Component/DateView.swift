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
        let inputFormatter = ISO8601DateFormatter()
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "MM/dd/yyyy"
        
        if let date = inputFormatter.date(from: selectedDate) {
            return outputFormatter.string(from: date)
        } else {
            return selectedDate
        }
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
                .background(.thinMaterial)
                .cornerRadius(10)
            }
        }
    }
}


#Preview {
    DateView(label: "Start Date", selectedDate: "Apr 10, 2025")
        .environmentObject(LanguageManager())
}

