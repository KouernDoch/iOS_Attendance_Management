//
//  CustomSubmitRequestButton.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct CustomSubmitRequestButton : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    let iconUrl: String
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action:action){
            Image(systemName: iconUrl)
            Text(languageManager.localizedString(forKey: title))
                
                .padding(10)
        }
        .foregroundStyle(.whi)
        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
        .bold()
        .frame(maxWidth: .infinity)
        .background(.prime)
        .cornerRadius(10)
    }
}
