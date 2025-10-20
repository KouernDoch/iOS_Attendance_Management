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
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: label))
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 10){
                    Image(systemName: iconUrl)
                        .foregroundStyle(.prime)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedDate)
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    }
                }
                .frame(maxWidth: .infinity,alignment: .leading)
                .padding()
                .background(.thinMaterial)
                .cornerRadius(11)
            }
        }
    }
}


//#Preview {
//    DateView(label: "Start Date", selectedDate: Date())
//        .environmentObject(LanguageManager())
//}

