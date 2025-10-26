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
        VStack(spacing: 15){
            VStack(alignment: .center ,spacing: 5){
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                Text(languageManager.localizedString(forKey: caption))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .foregroundStyle(.gra)
            }
            HStack(alignment: .top, spacing: 15){
                Image(systemName: "exclamationmark.triangle")
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .foregroundStyle(.warning)
                VStack(alignment: .leading ,spacing: 4){
                    Text(languageManager.localizedString(forKey: "Monthly Leave Status"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Group{
                        Text(languageManager.localizedString(forKey: "Used this month: \(permission)"))
                        Text(languageManager.localizedString(forKey: "Remaining before warning: \(warning)"))
                    }
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .foregroundStyle(.gra)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.warning.opacity(0.1))
            .cornerRadius(15)
            .overlay{
                RoundedRectangle(cornerRadius: 15)
                    .stroke(.warning.opacity(0.8), style: StrokeStyle(lineWidth: 0.4))
            }
        }
    }
}

#Preview {
    CustomHeaderRequest(title: "Leave Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
        .padding()
        .environmentObject(LanguageManager.shared)
}
