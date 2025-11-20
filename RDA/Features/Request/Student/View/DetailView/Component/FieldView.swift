//
//  FieldView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct FieldView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    let labelName : String
    var text : String
    var body: some View {
        VStack(alignment: .leading, spacing: 15){
            Text(languageManager.localizedString(forKey: labelName))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            ZStack(alignment: .topTrailing) {
                HStack() {
                    Text(text)
                        .foregroundColor(.gra)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical,16)
                .padding(.horizontal)
                .background(.thinMaterial)
                .cornerRadius(10)
                
            }
        }
    }
}
