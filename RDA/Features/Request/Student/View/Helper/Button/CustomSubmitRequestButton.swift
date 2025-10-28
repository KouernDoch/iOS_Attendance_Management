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
            HStack{
                Image(systemName: iconUrl)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                Text(languageManager.localizedString(forKey: title))
                    .padding(14)
            }
            .foregroundStyle(.whi)
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            .bold()
            .frame(maxWidth: .infinity)
            .background(.secon)
        }
        .bold()
        .cornerRadius(15)
    }
}

#Preview {
    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request"){
        
    }
    .environmentObject(LanguageManager.shared)
}
