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
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: labelName))
            ZStack(alignment: .topTrailing) {
                
                HStack() {
                    Text(text)
                        .foregroundColor(.gra)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.thinMaterial)
                .cornerRadius(11)
                
            }
        }
    }
}
