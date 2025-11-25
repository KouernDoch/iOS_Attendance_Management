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
        VStack(alignment: .leading, spacing: 10){
            Text(languageManager.localizedString(forKey: labelName))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 15){
                    if(colorScheme == .dark){
                        if(isViewOnly){
                            Image(systemName: iconUrl)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.white)
                        }
                        VStack(alignment: .leading) {
                            Text(duration)
                                .foregroundStyle(.white)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                        }
                        Spacer()
                        if(!isViewOnly){
                            Image(systemName: iconUrl)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.white)
                        }
                    }else{
                        if(isViewOnly){
                            Image(systemName: iconUrl)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                        }
                        VStack(alignment: .leading) {
                            Text(duration)
                                .foregroundStyle(.gra)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                        }
                        Spacer()
                        if(!isViewOnly){
                            Image(systemName: iconUrl)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                        }
                    }
                }
                .padding(.vertical, 16)
                .padding(.horizontal)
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

//#Preview {
//    DurationLabel(duration: "10", isViewOnly: true)
//        .environmentObject(LanguageManager.shared)
//}
