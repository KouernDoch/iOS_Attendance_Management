//
//  CustomHeaderRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct CustomHeaderRequest: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
//    @Environment(\.dismiss) private var dismiss
    
    let title: String
    let caption: String
    let warning: String
    let permission: String
    var body: some View {
        VStack(alignment: .center ,spacing: 5){
            Text(languageManager.localizedString(forKey: title))
            Text(languageManager.localizedString(forKey: caption))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                .foregroundStyle(.gra)
        }
        HStack(alignment: .top, spacing: 13){
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(.warning)
            VStack(alignment: .leading ,spacing: 4){
                Text(languageManager.localizedString(forKey: "Monthly Leave Status"))
                Group{
                    Text(languageManager.localizedString(forKey: "Used this month: \(permission)"))
                    Text(languageManager.localizedString(forKey: "Remaining before warning: \(warning)"))
                }
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .foregroundStyle(.gra)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.warning.opacity(0.1))
        .cornerRadius(12)
        .overlay{
            RoundedRectangle(cornerRadius: 12)
                .stroke(.warning.opacity(0.8), style: StrokeStyle(lineWidth: 1))
        }
    }
}
