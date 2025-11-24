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
//    @Environment(\.dismiss) private var dismiss
    
    let iconUrl: String
    let title: String
    var isFormValid: Bool = true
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
            .background(isFormValid ? .secon : .secon.opacity(0.4))
        }
        .disabled(isFormValid ? false : true)
        .bold()
        .cornerRadius(25)
    }
}

#Preview {
    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request"){
        
    }
    .environmentObject(LanguageManager.shared)
}
