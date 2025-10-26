//
//  ResetButtonView.swift
//  RDA
//
//  Created by sovanara  on 17/10/25.
//

import SwiftUI

struct ResetButtonView : View {
    
    @EnvironmentObject var languageManager: LanguageManager
    var geometry: GeometryProxy
    
    enum ResetType {
        case role
        case dateRange
        case department
        case status
        case all
    }
    
    let resetType: ResetType
    let onReset: () -> Void
    
    var body: some View {
        Button(action : {
            onReset()
        }){
            Text(languageManager.localizedString(forKey: "reset"))
                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.032 ))
                .fontWeight(.medium)
        }

    }
}
