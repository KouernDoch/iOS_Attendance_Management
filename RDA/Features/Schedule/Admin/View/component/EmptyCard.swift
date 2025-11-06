//
//  EmptyCard.swift
//  RDA
//
//  Created by sovanara  on 4/11/25.
//

import SwiftUI
import Foundation

struct EmptyCard : View {
    @EnvironmentObject var languageManager : LanguageManager
    var body: some View {
        GeometryReader { geometry in
            VStack{
                HStack{
                    Spacer()
                    Image("empty_excel")
                        .resizable()
                        .frame(width: geometry.size.width*0.6 , height: geometry.size.height*0.31)
                    Spacer()
                }
                VStack(spacing: 10){
                    Text(languageManager.localizedString(forKey: "oops_no_data"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .extraLargeTitle2).pointSize))
                        .fontWeight(.semibold)
                    Text(languageManager.localizedString(forKey: "data_will_appear_once_items_added"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    EmptyCard()
        .environmentObject(LanguageManager.shared)
}
