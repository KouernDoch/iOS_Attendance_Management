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
                        .foregroundColor(colorScheme == .light ? Color.gray : Color.white)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical,16)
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
