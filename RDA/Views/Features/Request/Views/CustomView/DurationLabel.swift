//
//  DurationLabel.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI
struct DurationLabel : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    let duration: String
    var isViewOnly: Bool = false
    var labelName : String = "Duration"
    var iconUrl : String = "clock.arrow.circlepath"
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: labelName))
            ZStack(alignment: .topTrailing) {
                HStack{
                    if(isViewOnly){
                        Image(systemName: iconUrl)
                            .foregroundStyle(.prime)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(duration)
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//                        Text(languageManager.localizedString(forKey: "Total overtime hours"))
//                            .foregroundStyle(.secondary)
//                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    }
                    Spacer()
                    if(!isViewOnly){
                        Image(systemName: iconUrl)
                            .foregroundStyle(.prime)
                    }
                }
                .padding()
                .background(.thinMaterial)
                .cornerRadius(11)
                
            }
        }
    }
}
