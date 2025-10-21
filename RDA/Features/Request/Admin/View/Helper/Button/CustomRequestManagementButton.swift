//
//  CustomRequestManagementButton.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI
struct CustomRequestManagementButton : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    let iconUrl: String
    let title: String
    var color: Color = .prime
    let action: () -> Void
    var body: some View {
        Button(action:action){
            Capsule()
                .strokeBorder(Color.whi.opacity(0.5), lineWidth: 5)
                .frame(width: 37, height: 37)
                .overlay(alignment: .center) {
                    Image(systemName: iconUrl)
                        .foregroundStyle(color)
                        .padding(7)
                        .background(.white)
                        .clipShape(Capsule())
                }
            Text(languageManager.localizedString(forKey: title))
                .padding(15)
        }
        .foregroundStyle(.whi)
        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
        .bold()
        .frame(maxWidth: .infinity)
        .background(color)
        .cornerRadius(10)
    }
}

#Preview {
    CustomRequestManagementButton(iconUrl: "checkmark", title: "Reject"){
        
    }
    .environmentObject(LanguageManager.shared)
}


