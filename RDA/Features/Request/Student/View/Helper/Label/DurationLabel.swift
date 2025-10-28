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
        VStack(alignment: .leading, spacing: 15){
            Text(languageManager.localizedString(forKey: labelName))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            ZStack(alignment: .topTrailing) {
                HStack{
                    if(isViewOnly){
                        Image(systemName: iconUrl)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            .foregroundStyle(.prime)
                    }
                    VStack(alignment: .leading) {
                        Text(duration)
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                    }
                    Spacer()
                    if(!isViewOnly){
                        Image(systemName: iconUrl)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            .foregroundStyle(.prime)
                    }
                }
                .padding(.vertical, 16)
                .padding(.horizontal)
                .background(.thinMaterial)
                .cornerRadius(15)
                
            }
        }
    }
}

#Preview {
    DurationLabel(duration: "10", isViewOnly: true)
        .environmentObject(LanguageManager.shared)
}
